sub w { my $p = caller; $p } package Q; print main::w(), "\n";
