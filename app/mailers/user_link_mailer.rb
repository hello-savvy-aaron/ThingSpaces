class UserLinkMailer < ApplicationMailer
  def send_user_link(user_link, email, host:)
    @user_link = user_link
    @short_url = user_link.short_url(host: host)
    @friendly_url = user_link.friendly_url(host: host)
    @name = user_link.name
    @destination_url = user_link.metadata["url"]

    # Generate QR code SVG for email
    qrcode = RQRCode::QRCode.new(@short_url)
    @qr_svg = qrcode.as_svg(
      module_size: 6,
      standalone: true,
      use_path: true,
      viewbox: true
    )

    mail(
      to: email,
      subject: "Your QR Code#{@name.present? ? " for #{@name}" : ''} - #{@user_link.short_code}"
    )
  end
end
