require 'rails_helper'

RSpec.describe "Mentors", type: :request do
  it "mentor_path exists" do
    expect(mentor_path).to eq("/mentor")
  end
end
