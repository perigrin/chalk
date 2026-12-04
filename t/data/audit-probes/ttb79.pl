my $s = "aab"; for (1..3) { $s =~ /a/g; } print defined pos($s) ? pos($s) : "u", "\n";
