# MCOimg for Beacon

Source revision [zjs81/meshcore-open c48e98f7](https://github.com/zjs81/meshcore-open/tree/c48e98f770a72a253a1f4e7253c7e2031dd9022c/lib).
The MIT licence and the original upstream notice are included here. The application only displays pictures.

- Keep the v3 and v4 codec dependencies under `lib/helpers/mcoimg` and the MCOtxt runtime under `lib/MCOtxt`. The generated model imports point to this local package.
- Only the painting portion of `lib/widgets/mcoimg/mcoimg_renderer.dart` is used. The host app supplies presentation and consent controls.
- Validate the v4 Base91 round trip and decode the body once. Count repeated raster layers as well as pixels. Limit a document to 16 layers, 262144 raster pixels, 4096 figures, 16384 path points, 4096 text runes and eight nested groups.
- Keep the app's interoperable examples and malformed cases in `test/packets`. When updating the source, run the packet tests before the full Flutter suite.

The reference vectors come from MeshCore Open issue #739 and the MIT-licensed MCOimg v4 reference fixtures distributed with [MeshMonitor](https://github.com/Yeraze/meshmonitor/tree/c75739e0c52c87a5d38d8197ea55354518b056fa/src/utils/mcoImage/__fixtures__).
