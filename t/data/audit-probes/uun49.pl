sub c1 { my $x = shift; $x == 1 and return "one"; $x == 2 and return "two"; () } my @a = map { scalar(my @t = c1($_)) } 1..3; print "@a\n";
