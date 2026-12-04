my $s = "aaabccdddd"; my $o = ""; while ($s =~ /((.)\2*)/g) { $o .= length($1) . $2 } my $d = ""; $d .= $2 x $1 while $o =~ /(\d+)(\D)/g; print "$o $d\n";
