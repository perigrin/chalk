use v5.42; no warnings;
sub f ($r) { undef @$r; return scalar @$r } my @z = (1,2); print f(\@z), "<@z>\n";
