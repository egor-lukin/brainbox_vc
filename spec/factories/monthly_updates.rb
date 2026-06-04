FactoryBot.define do
  factory :monthly_update do
    association :startup
    raw_transcript_text { "This month we hit 100 MRR. We hypothesize pricing is wrong." }
  end
end
