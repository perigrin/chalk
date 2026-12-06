sub f1 { 1 } sub f2 { 2 } my @cb = (\&f1, \&f2); @cb = grep { $_ != main->can("f1") } @cb; print scalar(@cb), $cb[0]->(), "\n";
