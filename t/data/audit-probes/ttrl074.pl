$_ = 5; my $c = sub { $_ * 2 }; print $c->(), "\n"; for (7) { print $c->(), "\n" }
