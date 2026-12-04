use v5.38; use experimental 'class'; class P { our $made = 0; ADJUST { $made++ } } P->new for 1..2; say $P::made;
