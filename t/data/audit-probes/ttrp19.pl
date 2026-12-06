my $f = "/tmp/_trp_$$.s"; open(my $o, ">", $f) or die; print $o "abc\n"; close $o; rename $f, "$f.2" or die; print -e $f ? "old" : "gone", -e "$f.2" ? "new" : "none", "\n"; unlink "$f.2";
