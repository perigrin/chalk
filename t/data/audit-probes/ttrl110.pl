sub w { wantarray ? "l" : "s" } for my $e (w()) { print $e } print w() . "", "\n";
