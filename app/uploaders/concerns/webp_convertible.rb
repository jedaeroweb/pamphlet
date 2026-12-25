# 올린 이미지를 WebP로 바꿔 저장한다. 썸네일은 변환된 원본에서 만들어지므로 함께 WebP가 된다.
# 파일 이름(확장자 포함)은 DB에 저장되므로, 예전에 올린 jpg/png 는 그대로 계속 보인다.
# (설치된 ImageMagick 에 WebP 지원이 없을 수 있어 RMagick 대신 libvips 를 쓴다)
module WebpConvertible
  extend ActiveSupport::Concern

  WEBP_QUALITY = 80

  included do
    include CarrierWave::Vips
    process :convert_to_webp
  end

  def convert_to_webp
    return if version_name || file.extension.to_s.casecmp?("webp")

    animated = file.extension.to_s.casecmp?("gif")
    vips! do |builder|
      builder = builder.loader(n: -1) if animated # 움직이는 GIF 는 모든 프레임을 유지
      builder.convert("webp").saver(Q: WEBP_QUALITY)
    end
  end

  def extension_allowlist
    %w[jpg jpeg gif png webp]
  end
end
