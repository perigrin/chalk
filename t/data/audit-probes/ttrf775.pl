my $x = {k => 1}; for ($x->{k}) { undef $x->{k}; print $_ // "u", "\n" }
