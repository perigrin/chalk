use v5.38; use experimental 'class'; class P { our $made = 5; ADJUST { $made++ } } P->new; say $P::made;
