my $s = "a1b22c333"; my $t = ""; while ($s =~ /([a-z])(\d+)/g) { $t .= "$1=$2@{[pos($s)]};" } print "$t\n"; my $u = join ",", map { "$_->[0]$_->[1]" } map { [/(.)(.)/] } qw(ab cd); print "$u\n";
