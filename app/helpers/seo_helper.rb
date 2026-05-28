module SeoHelper
  # Default meta tags for the application
  def default_meta_tags
    {
      site_name: "ThingSpaces",
      title: "ThingSpaces - Free QR Code Generator with Memorable Short Links",
      description: "Create QR codes instantly with memorable, easy-to-share short URLs. Free QR code generator with no sign-up required. Perfect for marketing, events, and business cards.",
      keywords: "free qr code generator, qr code maker, custom qr code, memorable short links, url shortener, qr code with short url",
      og: {
        title: "ThingSpaces - Free QR Code Generator",
        description: "Create QR codes with memorable short links like 'ancient-waterfall' instead of random codes",
        type: "website",
        url: request.original_url
      },
      twitter: {
        card: "summary_large_image",
        title: "ThingSpaces - Free QR Code Generator",
        description: "Create QR codes with memorable short links"
      }
    }
  end

  # Generate page-specific meta tags
  def page_meta_tags(title: nil, description: nil, image: nil, **options)
    meta = default_meta_tags

    if title
      meta[:title] = "#{title} | ThingSpaces"
      meta[:og][:title] = title
      meta[:twitter][:title] = title
    end

    if description
      meta[:description] = description
      meta[:og][:description] = description
      meta[:twitter][:description] = description
    end

    if image
      meta[:og][:image] = image_url(image)
      meta[:twitter][:image] = image_url(image)
    end

    meta.merge(options)
  end

  # Generate structured data for SEO/AIO/AEO
  def structured_data(type, **properties)
    data = {
      "@context" => "https://schema.org",
      "@type" => type
    }.merge(properties)

    tag.script(JSON.pretty_generate(data), type: "application/ld+json")
  end

  # WebApplication structured data for the main app
  def web_application_schema
    structured_data("WebApplication",
      name: "ThingSpaces QR Code Generator",
      description: "Free QR code generator with memorable short links. Create custom QR codes instantly without sign-up.",
      url: root_url,
      applicationCategory: "UtilitiesApplication",
      operatingSystem: "Web Browser",
      offers: {
        "@type" => "Offer",
        price: "0",
        priceCurrency: "USD"
      },
      featureList: [
        "Instant QR code generation",
        "Memorable short URLs",
        "No registration required",
        "SVG download format",
        "URL shortening included"
      ]
    )
  end

  # SoftwareApplication schema for AI/Answer Engines
  def software_application_schema
    structured_data("SoftwareApplication",
      name: "ThingSpaces",
      applicationCategory: "BusinessApplication",
      offers: {
        "@type" => "Offer",
        price: "0"
      },
      aggregateRating: {
        "@type" => "AggregateRating",
        ratingValue: "5.0",
        ratingCount: "1"
      }
    )
  end

  # FAQ schema for answer engines (Google, Perplexity, ChatGPT)
  def faq_schema(questions_and_answers)
    structured_data("FAQPage",
      mainEntity: questions_and_answers.map do |q, a|
        {
          "@type" => "Question",
          name: q,
          acceptedAnswer: {
            "@type" => "Answer",
            text: a
          }
        }
      end
    )
  end
end
