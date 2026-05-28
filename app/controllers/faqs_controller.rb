class FaqsController < ApplicationController
  allow_unauthenticated_access

  def index
    @meta_tags = page_meta_tags(
      title: "Frequently Asked Questions",
      description: "Common questions about ThingSpaces QR code generator. Learn how to create, customize, and use QR codes with memorable short links."
    )
  end
end
