package A; sub hi { "A" } package C; our @ISA = ('A'); package main; my $o = bless {}, 'C'; print $o->hi; *C::hi = sub { "C" }; print $o->hi, "\n";
