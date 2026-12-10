my $s = "ab\ncd\n"; for my $line (split /(?<=\n)/, $s) { my $nl = $line =~ s/\n\z// ? "\n" : ''; print "[$line]$nl" }
