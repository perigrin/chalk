my @l; my $add = sub { push @l, @_ }; $add->(1, 2); $add->(3); print "@l\n";
