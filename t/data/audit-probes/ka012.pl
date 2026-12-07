my $st = { c => [split //, "ab{3}x"], i => 2 }; my $rest = join '', $st->{c}->@[ $st->{i} .. $st->{c}->$#* ]; print "$rest\n"; print $rest =~ /\A\{(\d+)\}/ ? "n=$1\n" : "no\n";
