sub f1 { 1 } my $c = main->can("f1") || sub { 0 }; print $c->(), "\n";
