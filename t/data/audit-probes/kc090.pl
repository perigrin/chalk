my %h; my @p = (['a', 1], ['b', 2], ['a', 3]); $h{ $_->[0] }{sum} += $_->[1] for @p; print "$h{a}{sum} $h{b}{sum}\n";
