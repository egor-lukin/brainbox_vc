require 'rails_helper'

RSpec.describe StartupRequest, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:industry).with_values('fintech' => 'fintech', 'edtech' => 'edtech', 'healthtech' => 'healthtech', 'saas' => 'saas', 'marketplace' => 'marketplace', 'other' => 'other').backed_by_column_of_type(:string) }
    it { is_expected.to define_enum_for(:stage).with_values('pre_seed' => 'pre_seed', 'seed' => 'seed', 'series_a' => 'series_a').backed_by_column_of_type(:string) }
    it { is_expected.to define_enum_for(:status).with_values('not_sent' => 'not_sent', 'sent' => 'sent').backed_by_column_of_type(:string) }
  end

  describe 'store_accessor' do
    let(:startup_request) { build(:startup_request, :with_all_fields) }

    it 'accesses team_users from request_data' do
      expect(startup_request.team_users).to eq('Alice, Bob')
    end

    it 'accesses round from request_data' do
      expect(startup_request.round).to eq('1M')
    end

    it 'accesses assessment from request_data' do
      expect(startup_request.assessment).to eq('10M')
    end

    it 'accesses goal from request_data' do
      expect(startup_request.goal).to eq('Expand to EU')
    end

    it 'accesses mrr from request_data' do
      expect(startup_request.mrr).to eq('50000')
    end

    it 'accesses clients_count from request_data' do
      expect(startup_request.clients_count).to eq('100')
    end

    it 'accesses main_question from request_data' do
      expect(startup_request.main_question).to eq('How to scale?')
    end
  end

  describe 'default values' do
    let(:startup_request) { build(:startup_request) }

    it 'has status default of not_sent' do
      expect(startup_request.status).to eq('not_sent')
    end
  end

  describe 'factory' do
    it 'builds a valid startup_request' do
      startup_request = build(:startup_request)
      expect(startup_request).to be_valid
    end

    it 'creates a valid startup_request with :with_all_fields trait' do
      startup_request = create(:startup_request, :with_all_fields)
      expect(startup_request).to be_persisted
      expect(startup_request.team_users).to eq('Alice, Bob')
    end
  end
end
