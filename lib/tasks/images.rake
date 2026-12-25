namespace :images do
  desc "이미 올라간 jpg/png/gif 이미지를 WebP로 변환 (예전 파일은 지우지 않음)"
  task webp: :environment do
    { Gallery => :photo, BlogPicture => :picture, UserPicture => :picture }.each do |model, column|
      model.uploaders[column].remove_previously_stored_files_after_update = false

      model.unscoped.find_each do |record|
        uploader = record.public_send(column)
        name = record.read_attribute(column)
        next if name.blank? || File.extname(name).casecmp?(".webp")

        Tempfile.create(["webp", File.extname(name)], binmode: true) do |temp|
          temp.write(uploader.read)
          temp.flush
          upload = CarrierWave::SanitizedFile.new(tempfile: temp, filename: name.sub(/_\h{16}(?=\.\w+\z)/, ""))
          record.public_send("#{column}=", upload)
          raise record.public_send("#{column}_processing_error") if record.public_send("#{column}_processing_error")

          record.save!(validate: false, touch: false)
        end
        puts "#{model.name}##{record.id}: #{name} -> #{record.read_attribute(column)}"
      rescue StandardError => e
        warn "#{model.name}##{record.id}: 변환 실패 (#{e.class}: #{e.message})"
      end
    end
  end
end
