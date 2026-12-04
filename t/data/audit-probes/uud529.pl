my $x = {a=>1};  my @l = (values(%$x), $x->{a} = 9); print join(",", map { $_ // "u" } @l), "\n";
