sub proto($$) { } print prototype(\&proto), prototype("proto"), defined prototype(sub { }) ? "d" : "u", "\n";
