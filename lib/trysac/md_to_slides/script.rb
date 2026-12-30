# frozen_string_literal: true

module Trysac
  module MdToSlides
    # Keyboard and address-hash navigation script for the slide deck.
    module Script
      module_function

      # Returns the JavaScript source for keyboard and hash navigation.
      def javascript
        <<~JS
          (function() {
            document.body.classList.add('js-enabled');
            const slides = document.querySelectorAll('.slide');
            if (slides.length === 0) return;
            let currentIndex = 0;

            function showSlide(index) {
              if (index < 0) index = 0;
              if (index >= slides.length) index = slides.length - 1;
              slides.forEach((slide, i) => {
                slide.classList.toggle('active', i === index);
              });
              currentIndex = index;
              history.replaceState(null, null, '#' + slides[index].id);
            }

            function handleHash() {
              const target = document.getElementById(location.hash.slice(1));
              const slide = target ? target.closest('.slide') : null;
              showSlide(Array.from(slides).indexOf(slide));
            }

            window.addEventListener('hashchange', handleHash);
            document.addEventListener('keydown', (event) => {
              if (event.altKey || event.ctrlKey || event.metaKey) return;
              switch (event.key) {
                case 'ArrowRight':
                  showSlide(currentIndex + 1);
                  break;
                case 'ArrowLeft':
                  showSlide(currentIndex - 1);
                  break;
                case 'Home':
                  showSlide(0);
                  break;
                case 'End':
                  showSlide(slides.length - 1);
                  break;
              }
            });

            handleHash();
          })();
        JS
      end
    end
  end
end
