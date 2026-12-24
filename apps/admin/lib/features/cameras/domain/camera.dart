/// A camera of a station (spec cameras); its id is the stream name.
typedef AdminCamera = ({String id, String stationId, String name});

/// Tiles across × rows that fit the screen; more cameras scroll.
enum CameraLayout {
  twoByTwo(2, 2, '2×2'),
  threeByTwo(3, 2, '3×2'),
  fourByFour(4, 4, '4×4');

  const CameraLayout(this.columns, this.rows, this.label);

  final int columns;
  final int rows;
  final String label;
}
