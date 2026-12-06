 const path = require('path');

 module.exports = {
  // A production build, without source maps, which are for local
  // debugging: build with --mode development for those (SEED-D86).
  mode: "production",
  entry: {
    iface: [ './node_modules/codemirror/dist/index.js', './cm-app.js' ],
  },
  output: {
    filename: '[name].bundle.js',
    path: path.resolve(__dirname, 'build'),
  }
 };
