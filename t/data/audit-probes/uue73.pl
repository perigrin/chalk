my $x = "v"; my @x = (1); my %x = (k=>2); my $s = "$x[0]$x{k}${x}[0]${x}{k}$x\[0]$x\{k}@{x}"; my $e = "a\@b\$c\\d\"e\tf"; print "$s|$e|", 'a\nb\'c\\d', "\n";
