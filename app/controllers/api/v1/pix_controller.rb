# app/controllers/api/v1/pix_controller.rb
class Api::V1::PixController < ApplicationController
  def create
    # Em um cenário real, você buscaria esses dados de um modelo (ex: Store)
    pix_string = Pix::GeneratorService.new(
      key: params[:key],     # ex: "000.000.000-00" ou "email@doc.com"
      name: params[:name],   # ex: "Minha Loja"
      city: params[:city],   # ex: "SAO PAULO"
      amount: params[:amount].to_f > 0 ? params[:amount].to_f : nil
    ).export

    qrcode = RQRCode::QRCode.new(pix_string)
    png = qrcode.as_png(
      bit_depth: 1,
      border_modules: 4,
      color_mode: ChunkyPNG::COLOR_GRAYSCALE,
      color: 'black',
      file: nil,
      fill: 'white',
      module_px_size: 6,
      resize_exactly_to: false,
      resize_gte_to: false,
      size: 400
    )

    render json: {
      pix_code: pix_string,
      qrcode_base64: "data:image/png;base64,#{Base64.strict_encode64(png.to_s)}"
    }
  end
end