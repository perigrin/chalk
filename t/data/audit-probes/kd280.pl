my $s = $ENV{CHALK_NO_SUCH} // 'ab'; my $r = \$s; my %h = (k => $s); $h{k} .= 'z'; my $t = [ $$r ]; $t->[0] .= 'y'; print "$h{k} $t->[0] $s\n";
