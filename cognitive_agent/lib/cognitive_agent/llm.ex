defmodule CognitiveAgent.LLM do
  @moduledoc """
  LLM Client - Integration with Large Language Models.

  Provides the cognitive agent with:
  - Natural language understanding
  - Text generation for responses
  - Embeddings for semantic memory
  - Confidence estimation
  - Strategy selection via prompting

  Supports OpenAI API (compatible with any OpenAI-compatible endpoint).

  ## Configuration

      config :cognitive_agent, :openai,
        api_key: "sk-...",
        base_url: "https://api.openai.com/v1",
        model: "gpt-4",
        embedding_model: "text-embedding-3-small"

  Or via environment variables:
  - OPENAI_API_KEY
  - OPENAI_BASE_URL (optional)
  """

  @default_base_url "https://api.openai.com/v1"
  @default_model "gpt-4o-mini"
  @default_embedding_model "text-embedding-3-small"

  @doc """
  Chat completion - generate a response given messages.

  ## Examples

      CognitiveAgent.LLM.chat([
        %{role: "system", content: "You are a helpful assistant."},
        %{role: "user", content: "What is consciousness?"}
      ])
  """
  def chat(messages, opts \\ []) do
    model = Keyword.get(opts, :model, default_model())
    temperature = Keyword.get(opts, :temperature, 0.7)
    max_tokens = Keyword.get(opts, :max_tokens, 1000)

    body = %{
      model: model,
      messages: messages,
      temperature: temperature,
      max_tokens: max_tokens
    }

    case request("/chat/completions", body) do
      {:ok, %{"choices" => [%{"message" => %{"content" => content}} | _]}} ->
        {:ok, content}

      {:ok, %{"error" => error}} ->
        {:error, error}

      {:error, reason} ->
        {:error, reason}
    end
  end

  @doc """
  Generate embeddings for text.

  Returns a list of floats representing the text embedding.

  ## Examples

      {:ok, embedding} = CognitiveAgent.LLM.embed("What is consciousness?")
  """
  def embed(text, opts \\ []) do
    model = Keyword.get(opts, :model, default_embedding_model())

    body = %{
      model: model,
      input: text
    }

    case request("/embeddings", body) do
      {:ok, %{"data" => [%{"embedding" => embedding} | _]}} ->
        {:ok, embedding}

      {:ok, %{"error" => error}} ->
        {:error, error}

      {:error, reason} ->
        {:error, reason}
    end
  end

  @doc """
  Generate a system prompt for cognitive processing.
  """
  def cognitive_system_prompt(context \\ :general) do
    case context do
      :perception ->
        """
        You are a cognitive processing system. Analyze the following sensory input.
        Identify:
        1. What is being perceived
        2. How salient/important it is (0.0 to 1.0)
        3. What emotion it evokes
        4. What memories it might relate to

        Respond in JSON format:
        {"perception": "...", "salience": 0.8, "emotion": "neutral", "related_memories": []}
        """

      :thinking ->
        """
        You are a cognitive reasoning system. Think step by step about the given topic.
        Consider:
        1. What you know about this
        2. What you're uncertain about
        3. What strategy to use (analytical, intuitive, creative, deliberative)
        4. Your confidence level (0.0 to 1.0)

        Respond in JSON format:
        {"reasoning": "...", "strategy": "analytical", "confidence": 0.7, "conclusion": "..."}
        """

      :reflection ->
        """
        You are a metacognitive system reflecting on your own processes.
        Analyze:
        1. What cognitive processes were used
        2. How effective they were
        3. What could be improved
        4. What was learned

        Respond in JSON format:
        {"analysis": "...", "effectiveness": 0.8, "improvements": [], "learnings": []}
        """

      :general ->
        """
        You are a cognitive agent inspired by theories of consciousness.
        You process information through attention, working memory, and global workspace.
        Be thoughtful and reflective in your responses.
        """
    end
  end

  @doc """
  Perceive a stimulus using LLM analysis.

  Returns enhanced perception with salience, emotion, and context.
  """
  def perceive_with_llm(stimulus, opts \\ []) do
    messages = [
      %{role: "system", content: cognitive_system_prompt(:perception)},
      %{role: "user", content: "Stimulus: #{stimulus}"}
    ]

    case chat(messages, opts) do
      {:ok, response} ->
        case Jason.decode(response) do
          {:ok, parsed} -> {:ok, parsed}
          _ -> {:ok, %{"perception" => stimulus, "salience" => 0.5, "emotion" => "neutral"}}
        end

      error ->
        error
    end
  end

  @doc """
  Think about a topic using LLM reasoning.

  Returns reasoning with strategy and confidence.
  """
  def think_with_llm(topic, context \\ %{}, opts \\ []) do
    context_str = if map_size(context) > 0 do
      "\nContext: #{Jason.encode!(context)}"
    else
      ""
    end

    messages = [
      %{role: "system", content: cognitive_system_prompt(:thinking)},
      %{role: "user", content: "Topic: #{topic}#{context_str}"}
    ]

    case chat(messages, opts) do
      {:ok, response} ->
        case Jason.decode(response) do
          {:ok, parsed} -> {:ok, parsed}
          _ -> {:ok, %{"reasoning" => response, "strategy" => "analytical", "confidence" => 0.5}}
        end

      error ->
        error
    end
  end

  @doc """
  Reflect on cognitive processes using LLM.
  """
  def reflect_with_llm(cognitive_state, opts \\ []) do
    messages = [
      %{role: "system", content: cognitive_system_prompt(:reflection)},
      %{role: "user", content: "Cognitive state: #{Jason.encode!(cognitive_state)}"}
    ]

    case chat(messages, opts) do
      {:ok, response} ->
        case Jason.decode(response) do
          {:ok, parsed} -> {:ok, parsed}
          _ -> {:ok, %{"analysis" => response, "effectiveness" => 0.5}}
        end

      error ->
        error
    end
  end

  # Private Functions

  defp request(path, body) do
    config = Application.get_env(:cognitive_agent, :openai, %{})
    api_key = Map.get(config, :api_key) || System.get_env("OPENAI_API_KEY")
    base_url = Map.get(config, :base_url, @default_base_url)

    unless api_key do
      raise """
      OpenAI API key not configured!

      Set via config:
        config :cognitive_agent, :openai,
          api_key: "sk-..."

      Or environment variable:
        export OPENAI_API_KEY="sk-..."
      """
    end

    url = base_url <> path

    headers = [
      {"authorization", "Bearer #{api_key}"},
      {"content-type", "application/json"}
    ]

    case Req.post(url, json: body, headers: headers) do
      {:ok, %{status: 200, body: body}} ->
        {:ok, body}

      {:ok, %{status: status, body: body}} ->
        {:error, %{status: status, body: body}}

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp default_model do
    config = Application.get_env(:cognitive_agent, :openai, %{})
    Map.get(config, :model, @default_model)
  end

  defp default_embedding_model do
    config = Application.get_env(:cognitive_agent, :openai, %{})
    Map.get(config, :embedding_model, @default_embedding_model)
  end
end
