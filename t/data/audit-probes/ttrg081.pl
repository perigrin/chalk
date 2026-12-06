package P; sub new { bless {}, shift } package main; my $o = P->new; my @l = ($o, P->new); my ($f) = grep { $_ == $o } @l; print $f == $o ? "found" : "no", scalar(grep { $_ != $o } @l), "\n";
