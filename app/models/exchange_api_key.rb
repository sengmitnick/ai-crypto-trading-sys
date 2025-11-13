class ExchangeApiKey < ApplicationRecord
  belongs_to :user
  has_many :trading_strategies, dependent: :nullify
  has_many :trades, dependent: :destroy
  has_many :positions, dependent: :destroy

  validates :exchange_name, presence: true, inclusion: { in: %w[binance] }
  validates :api_key_encrypted, presence: true
  validates :api_secret_encrypted, presence: true

  before_validation :encrypt_credentials, if: -> { api_key.present? || api_secret.present? }

  attr_accessor :api_key, :api_secret

  scope :testnet, -> { where(is_testnet: true) }
  scope :mainnet, -> { where(is_testnet: false) }

  def display_name
    "#{exchange_name.capitalize} (#{is_testnet ? 'Testnet' : 'Live'})"
  end

  def masked_api_key
    return nil if api_key_encrypted.blank?
    "#{api_key_encrypted[0..7]}...#{api_key_encrypted[-4..]}"
  end

  def decrypt_api_key
    return nil if api_key_encrypted.blank?
    decrypt(api_key_encrypted)
  end

  def decrypt_api_secret
    return nil if api_secret_encrypted.blank?
    decrypt(api_secret_encrypted)
  end

  def update_last_used!
    touch(:last_used_at)
  end

  private

  def encrypt_credentials
    self.api_key_encrypted = encrypt(api_key) if api_key.present?
    self.api_secret_encrypted = encrypt(api_secret) if api_secret.present?
  end

  def encrypt(value)
    cipher = OpenSSL::Cipher.new('AES-256-CBC')
    cipher.encrypt
    cipher.key = encryption_key
    Base64.strict_encode64(cipher.update(value) + cipher.final)
  end

  def decrypt(encrypted_value)
    cipher = OpenSSL::Cipher.new('AES-256-CBC')
    cipher.decrypt
    cipher.key = encryption_key
    cipher.update(Base64.strict_decode64(encrypted_value)) + cipher.final
  end

  def encryption_key
    Digest::SHA256.digest(Rails.application.secret_key_base[0..31])
  end
end
