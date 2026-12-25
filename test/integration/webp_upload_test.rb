require "test_helper"

class WebpUploadTest < ActiveSupport::TestCase
  setup { @category = GalleryCategory.create!(title: "현장사진") }

  def create_gallery(path)
    Gallery.create!(gallery_category: @category, title: "현장 사진", content: "설명", photo: File.open(path)).reload
  end

  def vips_loader(path)
    Vips::Image.new_from_file(path).get("vips-loader")
  end

  test "올린 이미지와 썸네일이 WebP로 저장된다" do
    gallery = create_gallery(Rails.root.join("test/fixtures/files/avatar.png"))

    [gallery.photo, gallery.photo.small_thumb, gallery.photo.medium_thumb, gallery.photo.large_thumb].each do |photo|
      assert_equal ".webp", File.extname(photo.path)
      assert_match(/webp/, vips_loader(photo.path))
    end
    assert_equal [400, 300], Vips::Image.new_from_file(gallery.photo.large_thumb.path).size
  end

  test "움직이는 GIF는 프레임을 유지한다" do
    source = Rails.root.join("app/assets/images/ajax-loader.gif").to_s
    gallery = create_gallery(source)

    assert_equal Vips::Image.new_from_file(source).get("n-pages"), Vips::Image.new_from_file(gallery.photo.path).get("n-pages")
  end

  test "이미지가 아닌 파일은 받지 않는다" do
    gallery = Gallery.new(gallery_category: @category, title: "현장 사진", content: "설명", photo: File.open(Rails.root.join("Gemfile.lock")))

    assert_not gallery.valid?
    assert gallery.errors[:photo].any?
  end
end
