sub w { wantarray } for my $e (w()) { print defined $e ? "[$e]" : 'u' } print "\n";
