package C { sub new { bless { l => [] }, shift } sub l { $_[0]{l} } } package main; my $c = C->new; print $c->l->@* ? "y" : "n"; push $c->l->@*, 0; print $c->l->@* ? "y" : "n", "\n";
