package P; sub new { my $s = bless {}, shift; $s->{me} = $s; $s } package main; my $o = P->new; print $o->{me} == $o ? "same" : "diff", $o->{me}{me}{me} == $o ? "same" : "diff", "\n";
