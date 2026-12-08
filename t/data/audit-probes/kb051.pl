my $d = $ENV{CHALK_NO_SUCH} // 0; my $t = 0; my $i = 0; while ($i < 3) { $t += $i; if ($d) { $t += 10 / $d } $i++ } print "$t\n";
