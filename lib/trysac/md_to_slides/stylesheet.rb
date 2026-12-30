# frozen_string_literal: true

module Trysac
  module MdToSlides
    # Default stylesheet for the slide deck, including print styles.
    module Stylesheet
      module_function

      # Returns the slide deck stylesheet, including print rules.
      def css
        <<~CSS
          /* Basic reset */
          body {
            margin: 0;
            font-family: sans-serif;
            line-height: 1.5;
            color: #333;
          }
          .slides {
            max-width: 900px;
            margin: 0 auto;
            padding: 20px;
          }
          .slide {
            margin-bottom: 20px;
          }
          .notes {
            display: none;
          }
          /* Print styles */
          @media print {
            .slide {
              break-after: page;
            }
            .notes {
              display: none;
            }
          }
          /* JS-enabled presentation mode; not in print, where every slide has its page */
          @media screen {
            body.js-enabled .slides {
              max-width: none;
              padding: 0;
            }
            body.js-enabled .slide {
              display: none;
              margin-bottom: 0;
            }
            body.js-enabled .slide.active {
              display: block;
              height: 100vh;
              box-sizing: border-box;
              padding: 20px;
            }
          }
        CSS
      end
    end
  end
end
