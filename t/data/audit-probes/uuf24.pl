use v5.38; use experimental 'class'; class Cnt { my $made = 0; ADJUST { $made++ } sub made { $made } } Cnt->new for 1..3; say Cnt::made();
