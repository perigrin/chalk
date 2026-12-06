sub inv { my %h = @_; my %i = reverse %h; \%i } my $r = inv(a => 1, b => 2); print join(",", map { "$_=$r->{$_}" } sort keys %$r), "\n";
