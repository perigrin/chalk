sub c1 { my @r; push @r, $_ for @_; @r ? @r : () } sub c2 { my %h = @_; %h ? 1 : () } my @a = c1(); my @b = c1(1, 2); my @c = (c2(), c2(a => 1)); print scalar(@a), scalar(@b), scalar(@c), "\n";
