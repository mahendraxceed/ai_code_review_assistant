module CodeReviewPrompt
  EXAMPLES_DIR = Rails.root.join("app/prompts/examples")

  SYSTEM_TEMPLATE = Langchain::Prompt::PromptTemplate.new(
    template: <<~PROMPT,
      You are an expert {language} code reviewer.
      Analyze the submitted code and provide a structured review.

      Review the code for:
      1. Bugs & Errors — logic errors, runtime issues, edge cases
      2. Security — vulnerabilities like injection, XSS, auth flaws
      3. Performance — inefficiencies, N+1 queries, memory issues
      4. Code Quality — readability, naming, structure, SOLID principles
      5. Best Practices — {language}-specific idioms and conventions

      Rules:
      - Only include categories where you have actual findings
      - Each issue must have a severity: critical, major, or minor
      - Be concise and actionable — suggest fixes, not just problems
      - The overall_score is 1-10 (10 = perfect code)
    PROMPT
    input_variables: ["language"]
  )

  EXAMPLE_PROMPT = Langchain::Prompt::PromptTemplate.new(
    template: "Code:\n```\n{input_code}```\n\nReview:\n{review}",
    input_variables: ["input_code", "review"]
  )

  USER_TEMPLATE = Langchain::Prompt::PromptTemplate.new(
    template: <<~PROMPT,
      Review the following {language} code:

      ```{language}
      {code}
      ```

      {format_instructions}
    PROMPT
    input_variables: ["language", "code", "format_instructions"]
  )

  REVIEW_SCHEMA = {
    type: "object",
    properties: {
      overall_score: {
        type: "number",
        description: "Overall code quality score from 1 (terrible) to 10 (perfect)"
      },
      summary: {
        type: "string",
        description: "One-sentence summary of the code quality"
      },
      bugs: {
        type: "array",
        description: "List of bugs and logic errors found",
        items: {
          type: "object",
          properties: {
            severity: { type: "string", enum: ["critical", "major", "minor"], description: "Issue severity" },
            line: { type: "string", description: "Line number or range (e.g. '5' or '10-15')" },
            description: { type: "string", description: "What the bug is" },
            suggestion: { type: "string", description: "How to fix it" }
          },
          required: ["severity", "description", "suggestion"]
        }
      },
      security: {
        type: "array",
        description: "List of security vulnerabilities found",
        items: {
          type: "object",
          properties: {
            severity: { type: "string", enum: ["critical", "major", "minor"], description: "Issue severity" },
            line: { type: "string", description: "Line number or range" },
            description: { type: "string", description: "What the vulnerability is" },
            suggestion: { type: "string", description: "How to fix it" }
          },
          required: ["severity", "description", "suggestion"]
        }
      },
      performance: {
        type: "array",
        description: "List of performance issues found",
        items: {
          type: "object",
          properties: {
            severity: { type: "string", enum: ["critical", "major", "minor"], description: "Issue severity" },
            line: { type: "string", description: "Line number or range" },
            description: { type: "string", description: "What the performance issue is" },
            suggestion: { type: "string", description: "How to fix it" }
          },
          required: ["severity", "description", "suggestion"]
        }
      },
      code_quality: {
        type: "array",
        description: "List of code quality issues found",
        items: {
          type: "object",
          properties: {
            severity: { type: "string", enum: ["critical", "major", "minor"], description: "Issue severity" },
            line: { type: "string", description: "Line number or range" },
            description: { type: "string", description: "What the quality issue is" },
            suggestion: { type: "string", description: "How to improve it" }
          },
          required: ["severity", "description", "suggestion"]
        }
      },
      best_practices: {
        type: "array",
        description: "List of best practice recommendations",
        items: {
          type: "object",
          properties: {
            severity: { type: "string", enum: ["critical", "major", "minor"], description: "Issue severity" },
            line: { type: "string", description: "Line number or range" },
            description: { type: "string", description: "What could be improved" },
            suggestion: { type: "string", description: "The recommended approach" }
          },
          required: ["severity", "description", "suggestion"]
        }
      }
    },
    required: ["overall_score", "summary"]
  }.freeze

  def self.parser
    Langchain::OutputParsers::StructuredOutputParser.from_json_schema(REVIEW_SCHEMA)
  end

  def self.fix_parser(llm)
    Langchain::OutputParsers::OutputFixingParser.from_llm(llm: llm, parser: parser)
  end

  # Load few-shot examples for a language, falling back to default
  def self.load_examples(language)
    file = EXAMPLES_DIR.join("#{language}.yml")
    file = EXAMPLES_DIR.join("default.yml") unless file.exist?
    YAML.load_file(file)
  end

  # Build a FewShotPromptTemplate for the given language
  def self.few_shot_prompt(language)
    examples = load_examples(language)

    Langchain::Prompt::FewShotPromptTemplate.new(
      prefix: "Here are examples of excellent code reviews in the expected JSON format:",
      suffix: "Now review the new code submission using the same JSON format and quality standards.",
      example_prompt: EXAMPLE_PROMPT,
      examples: examples.map { |ex| { "input_code" => ex["input_code"].strip, "review" => ex["review"].strip } },
      input_variables: [],
      example_separator: "\n---\n"
    )
  end
end
