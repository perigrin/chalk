sub w { return (wantarray ? 'L' : 'S') . shift } print w('a'), ' ', scalar(w('b')), "\n";
