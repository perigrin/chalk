my $d = $ENV{CHALK_NO_SUCH} // 0; my $r = eval { 10 / $d }; print defined $r ? "r=$r" : "err", "\n"; print $@ =~ /division/ ? "div\n" : "no\n";
