my %x = (k => 1); my $g = sub { $x{j} = 5; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x{k}), "\n";
