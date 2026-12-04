my $s = "aab"; sub m1 { $_[0] =~ /a/g; } m1($s); m1($s); print pos($s), "\n";
