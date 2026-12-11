my $s = "aXbX"; while ($s =~ /X/g) { print pos($s) } print "[", pos($s) // 'u', "]\n";
