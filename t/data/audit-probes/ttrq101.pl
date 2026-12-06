my $curry = sub { my $f = shift; my @p = @_; sub { $f->(@p, @_) } }; my $add3 = $curry->(sub { $_[0] + $_[1] + $_[2] }, 1, 2); print $add3->(3), "\n";
