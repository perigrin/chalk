my $s = "aab"; $s =~ /a/g; my $h = { p => pos($s) }; print $h->{p}, "\n";
