my $s = "aab"; $s =~ /a/g; $s =~ s/b/c/; print defined pos($s) ? "d" : "u", "\n";
