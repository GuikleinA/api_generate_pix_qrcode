# app/services/pix/generator_service.rb
require 'crc'

module Pix
  class GeneratorService
    def initialize(key:, name:, city:, amount: nil, txid: "***")
      @key = key
      @name = normalize_text(name)
      @city = normalize_text(city)
      @amount = amount
      @txid = txid
    end

    def export
      payload = build_payload + "6304"
      
      # Cálculo manual do CRC16 CCITT (Padrão exato do PIX)
      crc = 0xFFFF
      payload.each_byte do |byte|
        crc ^= (byte << 8)
        8.times do
          if (crc & 0x8000) != 0
            crc = (crc << 1) ^ 0x1021
          else
            crc <<= 1
          end
        end
      end
      
      # Garante que o resultado seja 4 dígitos hexadecimais em maiúsculas
      final_crc = (crc & 0xFFFF).to_s(16).upcase.rjust(4, '0')
      
      payload + final_crc
    end

    private

    def build_payload
      [
        f("00", "01"), # Payload Format Indicator
        f("26", [
          f("00", "br.gov.bcb.pix"),
          f("01", @key)
        ].join),
        f("52", "0000"), # Merchant Category Code
        f("53", "986"),  # Currency (BRL)
        @amount ? f("54", sprintf("%.2f", @amount)) : nil,
        f("58", "BR"),
        f("59", @name[0..24]),
        f("60", @city[0..14]),
        f("62", f("05", @txid))
      ].compact.join
    end

    def f(id, value)
      "#{id}#{sprintf('%02d', value.length)}#{value}"
    end

    def normalize_text(text)
      return "" if text.nil?
      
      # Translitera (remove acentos), remove o que não for letra ou número e põe em caps
      I18n.transliterate(text)
          .gsub(/[^0-9A-Za-z ]/, '') # Remove tudo que não é letra, número ou espaço
          .upcase
          .strip
    end
  end
end