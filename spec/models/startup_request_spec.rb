require 'rails_helper'

RSpec.describe StartupRequest, type: :model do
  describe "validations" do
    subject do
      build(:startup_request, request_data: {
        "founder_name" => "Ivan Ivanov",
        "age" => "30",
        "city" => "Moscow",
        "strengths" => "product, sales",
        "achievements" => "grew MRR to 100k",
        "current_results" => "MVP launched",
        "help_needed" => "mentorship",
        "team_users" => "Alice, Bob",
        "round" => "1M",
        "assessment" => "10M",
        "goal" => "Expand to EU",
        "mrr" => "50000",
        "clients_count" => "100",
        "main_question" => "How to scale?"
      })
    end

    it "is valid with all required fields" do
      expect(subject).to be_valid
    end

    it "requires founder_name" do
      subject.founder_name = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:founder_name]).to be_present
    end

    it "requires age" do
      subject.age = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:age]).to be_present
    end

    it "requires city" do
      subject.city = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:city]).to be_present
    end

    it "requires strengths" do
      subject.strengths = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:strengths]).to be_present
    end

    it "requires achievements" do
      subject.achievements = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:achievements]).to be_present
    end

    it "requires current_results" do
      subject.current_results = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:current_results]).to be_present
    end

    it "requires help_needed" do
      subject.help_needed = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:help_needed]).to be_present
    end

    it "allows blank previous_job" do
      subject.previous_job = nil
      expect(subject).to be_valid
    end

    it "rejects previous_job longer than 25 chars" do
      subject.previous_job = "a" * 26
      expect(subject).not_to be_valid
      expect(subject.errors[:previous_job]).to be_present
    end

    it "accepts previous_job up to 25 chars" do
      subject.previous_job = "a" * 25
      expect(subject).to be_valid
    end

    it "rejects strengths longer than 90 chars" do
      subject.strengths = "a" * 91
      expect(subject).not_to be_valid
      expect(subject.errors[:strengths]).to be_present
    end

    it "accepts strengths up to 90 chars" do
      subject.strengths = "a" * 90
      expect(subject).to be_valid
    end
  end

  describe "store_accessor fields" do
    it "reads and writes founder_name" do
      r = StartupRequest.new
      r.founder_name = "Test"
      expect(r.founder_name).to eq("Test")
    end

    it "reads and writes is_part_time" do
      r = StartupRequest.new
      r.is_part_time = "true"
      expect(r.is_part_time).to eq("true")
    end
  end
end
