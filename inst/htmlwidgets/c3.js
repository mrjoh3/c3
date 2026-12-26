HTMLWidgets.widget({

  name: 'c3',

  type: 'output',

  factory: function(el, width, height) {

    var chart;
    var userSize = { width: null, height: null };
    var lastSize = { width: null, height: null };
    var resizeObserver = null;

    // C3 sets inline max-height on the container after every draw, which caps
    // flex and percentage containers at their initial or hidden-tab height.
    function clearContainerConstraints() {
      el.style.maxHeight = '';
      var svg = el.querySelector('svg');
      if (svg) {
        svg.style.display = 'block';
      }
    }

    // Subtract computed padding and border from border-box dimensions so
    // height: auto containers do not collapse or loop and padded boxes do not overflow.
    function getContentBoxSize() {
      var rect = el.getBoundingClientRect();
      var style = window.getComputedStyle ? window.getComputedStyle(el) : null;
      if (!style) {
        return { width: rect.width, height: rect.height };
      }
      var padX = (parseFloat(style.paddingLeft) || 0) + (parseFloat(style.paddingRight) || 0);
      var padY = (parseFloat(style.paddingTop) || 0) + (parseFloat(style.paddingBottom) || 0);
      var borderX = (parseFloat(style.borderLeftWidth) || 0) + (parseFloat(style.borderRightWidth) || 0);
      var borderY = (parseFloat(style.borderTopWidth) || 0) + (parseFloat(style.borderBottomWidth) || 0);
      return {
        width: Math.max(0, rect.width - padX - borderX),
        height: Math.max(0, rect.height - padY - borderY)
      };
    }

    function resizeChart() {
      if (!chart) {
        return;
      }

      clearContainerConstraints();

      var size = getContentBoxSize();
      var w = size.width;
      var h = size.height;

      // Skip while hidden or collapsed so zero dimensions never lock chart size.
      if (w <= 0 || h <= 0) {
        return;
      }

      var targetWidth = userSize.width !== null ? userSize.width : w;
      var targetHeight = userSize.height !== null ? userSize.height : h;

      if (targetWidth === lastSize.width && targetHeight === lastSize.height) {
        return;
      }

      lastSize = { width: targetWidth, height: targetHeight };

      chart.resize({
        height: targetHeight,
        width: targetWidth
      });

      clearContainerConstraints();
    }

    if (typeof ResizeObserver !== 'undefined') {
      resizeObserver = new ResizeObserver(function() {
        resizeChart();
      });
      resizeObserver.observe(el);
    }

    return {

      renderValue: function(x) {

          if (x.message !== undefined && x.message !== null) {
            el.innerText = x.message;
          }

          x.bindto = '#' + el.id;

          userSize = {
            width: x.size && x.size.width != null ? x.size.width : null,
            height: x.size && x.size.height != null ? x.size.height : null
          };
          lastSize = { width: null, height: null };

          el.style.maxHeight = '';
          var size = getContentBoxSize();
          var w = size.width;
          var h = size.height;

          if (w > 0 || h > 0) {
            if (!x.size) {
              x.size = {};
            }
            if (x.size.width == null && w > 0) {
              x.size.width = w;
            }
            if (x.size.height == null && h > 0) {
              x.size.height = h;
            }
            if (x.size.width != null && x.size.height != null) {
              lastSize = {
                width: x.size.width,
                height: x.size.height
              };
            }
          } else if (x.size && x.size.width == null && x.size.height == null) {
            delete x.size;
          }

          // this works because x.data always exists
          if (x.data.groups) {
            if (x.data.types) {
              x.data.groups = [x.data.groups]
            } else {
            x.data.groups = [x.data.groups.value]
            //console.log(x.data.groups);
            }
          }


          // Grid Lines
          var gridLinesX = (((x || {}).grid || {}).x || {}).lines,
              gridLinesY = (((x || {}).grid || {}).y || {}).lines;
          if (gridLinesX) {
            //x.grid.x.lines = [x.grid.x.lines]
            x.grid.x.lines = HTMLWidgets.dataframeToD3(x.grid.x.lines)
          }
          if (gridLinesY) {
            x.grid.y.lines = HTMLWidgets.dataframeToD3(x.grid.y.lines)
          }

          // Regions
          if (x.regions) {
            x.regions = HTMLWidgets.dataframeToD3(x.regions)
          }

          var origOnRendered = typeof x.onrendered === 'function' ? x.onrendered : null;
          x.onrendered = function() {
            clearContainerConstraints();
            if (origOnRendered) {
              return origOnRendered.apply(this, arguments);
            }
          };

          // Define the chart
          chart = c3.generate(
              x
          );

          clearContainerConstraints();

          //setTimeout(chart.flush, 300)


          // set colours using column headers
          //chart.data.colors({
          //  a: '#FFFFFF',
          //  b: '#000000'
          //});

      },

      resize: function(width, height) {
        resizeChart();
      }

    };

  }
});
