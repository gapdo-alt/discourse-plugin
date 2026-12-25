# frozen_string_literal: true

module ::Dating
  module Mbti
    AXES = {
      "EI" => %w[E I],
      "SN" => %w[S N],
      "TF" => %w[T F],
      "JP" => %w[J P],
    }.freeze

    # Three binary questions per axis keep the quiz short while avoiding ties.
    QUESTIONS = [
      { id: "q1", axis: "EI" },
      { id: "q2", axis: "EI" },
      { id: "q3", axis: "EI" },
      { id: "q4", axis: "SN" },
      { id: "q5", axis: "SN" },
      { id: "q6", axis: "SN" },
      { id: "q7", axis: "TF" },
      { id: "q8", axis: "TF" },
      { id: "q9", axis: "TF" },
      { id: "q10", axis: "JP" },
      { id: "q11", axis: "JP" },
      { id: "q12", axis: "JP" },
    ].freeze
    QUESTION_IDS = QUESTIONS.map { |q| q[:id] }.freeze
    TYPES =
      AXES.values
        .map { |letters| letters }
        .then { |pairs| pairs[0].product(pairs[1], pairs[2], pairs[3]).map(&:join) }
        .freeze

    module_function

    def normalize_answers(raw)
      return {} unless raw.respond_to?(:to_h)

      hash = raw.respond_to?(:to_unsafe_h) ? raw.to_unsafe_h : raw.to_h
      QUESTION_IDS.each_with_object({}) do |id, result|
        value = (hash[id] || hash[id.to_sym]).to_s.downcase
        result[id] = value if %w[a b].include?(value)
      end
    end

    def complete?(answers)
      normalized = normalize_answers(answers)
      normalized.length == QUESTION_IDS.length
    end

    def type_for(answers)
      normalized = normalize_answers(answers)
      return nil unless normalized.length == QUESTION_IDS.length

      AXES.map do |axis, letters|
        axis_questions = QUESTIONS.select { |q| q[:axis] == axis }
        a_votes = axis_questions.count { |q| normalized[q[:id]] == "a" }
        a_votes > (axis_questions.length / 2) ? letters[0] : letters[1]
      end.join
    end
  end
end
