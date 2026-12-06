package D; sub new { bless {n => $_[1]}, $_[0] } sub DESTROY { print "D$_[0]{n};" } package main; my %h = (a => D->new(1)); delete $h{a}; print "after\n";
