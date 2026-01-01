bool isNewerVersion(String current, String latest) {
  List<int> c = current.split('.').map(int.parse).toList();
  List<int> l = latest.split('.').map(int.parse).toList();

  for (int i = 0; i < c.length; i++) {
    if (l[i] > c[i]) return true;
    if (l[i] < c[i]) return false;
  }
  return false;
}