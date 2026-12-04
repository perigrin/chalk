my $o = bless {v => 1}, "O"; sub O::v { $_[0]{v} } my $s = "@{[ $o->v, ($o->{v} = 9) ]}"; print "$s\n";
