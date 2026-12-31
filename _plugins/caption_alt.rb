# frozen_string_literal: true
# Post-render hook: when an <img> has an empty alt and is directly followed by
# <div class="img-cap">...</div>, reuse the caption text as the alt text.
# An alt written in the article always wins.

require "jekyll"

module Birusupi
  module CaptionAlt
    PATTERN = %r{(<img\b[^>]*?\salt=)""([^>]*>(?:\s*</p>)?\s*<div class="img-cap">)(.*?)(</div>)}m.freeze

    def self.process(html)
      return html if html.nil? || !html.include?('class="img-cap"')

      html.gsub(PATTERN) do
        head, middle, caption, tail = Regexp.last_match.captures
        alt = caption.gsub(/<[^>]*>/, "").gsub(/\s+/, " ").strip.gsub('"', "&quot;")
        %(#{head}"#{alt}"#{middle}#{caption}#{tail})
      end
    end
  end
end

Jekyll::Hooks.register :posts, :post_render do |doc|
  next unless doc.output_ext == ".html"

  doc.output = Birusupi::CaptionAlt.process(doc.output)
end
