my $re = qr/(\d+)/; my $s = "a12b345"; my @m = $s =~ /$re/g; my ($f) = $s =~ /b$re/; my $re2 = qr/[a-z]$re/i; my @n = $s =~ /$re2/g; print "@m $f @n\n";
