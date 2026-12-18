module JsonLdHelper
  # 제목·본문에 </script> 같은 글자가 있어도 깨지지 않도록 이스케이프해서 출력
  def json_ld_script(data)
    content_tag(:script, json_escape(JSON.pretty_generate(data)).html_safe, type: 'application/ld+json')
  end

  def json_ld_tag(type='website', options: {})
    data = case type.to_s
           when "organization"
             {
               "@context": "https://schema.org",
               "@type": "Organization",
               "url": root_url,
               "name": options[:name] || Rails.application.class.module_parent_name,
               "contactPoint": {
                 "@type": "ContactPoint",
                 "telephone": options[:phone] || "+82-2-0000-0000",
                 "contactType": "customer service",
                 "areaServed": "KR",
                 "availableLanguage": ["Korean", "English"]
               },
               "sameAs": options[:same_as] || []
             }

           when "local_business"
             {
               "@context": "https://schema.org",
               "@type": options[:business_type] || "LocalBusiness",
               "name": options[:name] || "My Business",
               "image": options[:image] || image_url("store.jpg"),
               "address": {
                 "@type": "PostalAddress",
                 "streetAddress": options[:street] || "서울시 종로구 123",
                 "addressLocality": options[:city] || "서울",
                 "postalCode": options[:zip] || "03000",
                 "addressCountry": "KR"
               },
               "telephone": options[:phone] || "+82-2-0000-0000",
               "url": root_url
             }

           else
             {
               "@context": "https://schema.org",
               "@type": "WebSite",
               "url": root_url,
               "name": options[:name] || t(:application_name),
               "description":  t(:meta_description_home),
               "inLanguage": I18n.locale.to_s,
               "publisher": json_ld_publisher
             }
           end

    return data
  end

  def json_ld_for_blog(post)
    {
      "@context": "https://schema.org",
      "@type": "BlogPosting",
      "mainEntityOfPage": {
        "@type": "WebPage",
        "@id": blog_url(post)
      },
      "headline": post.title,
      "description": meta_description_text(post.description.presence || post.content),
      "image": absolute_url(post.blog_picture&.picture&.large_thumb&.url || image_url('intro1.jpg')),
      "author": {
        "@type": "Person",
        "name": post.user&.nickname || "익명"
      },
      "publisher": json_ld_publisher,
      "genre": post.blog_category.title || "블로그",
      "datePublished": post.created_at.iso8601,
      "dateModified": post.updated_at.iso8601
    }
  end

  def json_ld_for_gallery(gallery)
    {
      "@context": "https://schema.org",
      "@type": "ImageGallery",
      "name": gallery.title,
      "url": gallery_url(gallery),
      "image": {
          "@type": "ImageObject",
          "contentUrl": absolute_url(gallery.photo.url),
          "caption": gallery.title,
          "thumbnailUrl": absolute_url(gallery.photo.medium_thumb.url)
        },
      "datePublished": gallery.created_at.iso8601,
      "dateModified": gallery.updated_at.iso8601
    }
  end

  def json_ld_for_faq_page(faqs)
    {
      "@context": "https://schema.org",
      "@type": "FAQPage",
      "mainEntity": faqs.map do |faq|
        {
          "@type": "Question",
          "name": faq.title,
          "acceptedAnswer": {
            "@type": "Answer",
            "text": faq.content.to_plain_text
          }
        }
      end
    }
  end

  def json_ld_for_profile()
    {
      "@context": "https://schema.org",
      "@type": "ProfilePage",
      "mainEntity": {
        "@type": "Person",
        "name": "정진규",
        "url": t(:site_full_url),
        "image": asset_url('intro.jpg'),
        "jobTitle": "은퇴자",
        "birthDate": "1953-11-02"
      }
    }
  end

  def json_ld_for_article(record)
    {
      "@context": "https://schema.org",
      "@type": "Article",
      "headline": record.try(:title) || record.try(:name),
      "description": truncate(strip_tags(record.try(:content) || ""), length: 150),
      "author": {
        "@type": "Person",
        "name": record.try(:user)&.try(:name)
      },
      "datePublished": record.created_at.iso8601,
      "dateModified": record.updated_at.iso8601,
      "mainEntityOfPage": {
        "@type": "WebPage",
        "@id": polymorphic_url(record)   # <- 여기서 자동 처리
      }
    }
  end

  # 공지사항 단일 NewsArticle JSON-LD
  def json_ld_for_notice(notice)
    {
      "@context": "https://schema.org",
      "@type": "NewsArticle",
      "headline": notice.title,
      "datePublished": notice.created_at.iso8601,
      "dateModified": notice.updated_at.iso8601,
      "author": {
        "@type": "Person",
        "name": notice.user.nickname || "관리자"
      },
      "publisher": json_ld_publisher,
      "url": notice_url(notice),
      "description": meta_description_text(notice.content)
    }
  end

  # 공지사항 리스트 JSON-LD (ItemList)
  def json_ld_for_notice_list(notices)
    {
      "@context": "https://schema.org",
      "@type": "ItemList",
      "itemListElement": notices.map.with_index(1) do |notice, idx|
        {
          "@type": "ListItem",
          "position": idx,
          "url": notice_url(notice),
          "name": notice.title
        }
      end
    }
  end

  # 게시글 JSON-LD 공통 publisher
  def json_ld_publisher
    {
      "@type": "Organization",
      "name": t(:application_name),
      "url": root_url,
      "logo": {
        "@type": "ImageObject",
        "url": absolute_url(image_url("logo-512.png"))
      }
    }
  end

  # 찾아오시는 길: 모델하우스 / 현장 주소 (places: [{ label:, address: }])
  def json_ld_for_places(places)
    {
      "@context": "https://schema.org",
      "@graph": places.map { |place|
        {
          "@type": "Place",
          "name": "IPark 영통역 오피스텔 #{place[:label]}",
          "address": {
            "@type": "PostalAddress",
            "streetAddress": place[:address],
            "addressCountry": "KR"
          },
          "telephone": t(:tel)
        }
      }
    }
  end
end
