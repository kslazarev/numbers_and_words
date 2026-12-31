# frozen_string_literal: true

require 'spec_helper'

describe I18n, '#lt' do
  it 'uses the plural categories of Unicode CLDR' do
    forms = { one: 'one', few: 'few', other: 'other' }
    categories = { 'one' => [1, 21, 101, 1001], 'few' => [2, 9, 22, 29, 102, 1009], 'other' => [0, 10, 11, 12, 19, 20, 111, 112, 119, 1000] }
    plurals = categories.transform_values { |counts| counts.map { |count| described_class.backend.send(:pluralize, :lt, forms, count) }.uniq }

    expect(plurals).to eq('one' => ['one'], 'few' => ['few'], 'other' => ['other'])
  end

  # rails-i18n loads its own rule for Lithuanian after this gem's, with the categories of Unicode CLDR.
  it 'spells scale words with the plural rule of an application' do
    backend = described_class.backend
    described_class.backend = I18n::Backend::Simple.new.tap(&:eager_load!)
    rule = lambda do |count|
      next :other if (11..19).cover?(count % 100) || (count % 10).zero?

      count % 10 == 1 ? :one : :few
    end
    described_class.backend.store_translations(:lt, i18n: { plural: { rule: } })

    expect(described_class.with_locale(:lt) { [1_000, 2_000, 12_000, 21_000, 22_000, 5_000_000].map(&:to_words) })
      .to eq(['tūkstantis', 'du tūkstančiai', 'dvylika tūkstančių', 'dvidešimt vienas tūkstantis', 'dvidešimt du tūkstančiai', 'penki milijonai'])
  ensure
    described_class.backend = backend
  end
end
