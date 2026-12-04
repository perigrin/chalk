sub Foo::bar { 1 } my $o = bless {}, "Foo"; print Foo->can("bar") == \&Foo::bar ? "same" : "diff", $o->can("bar") == Foo->can("bar") ? "same" : "diff", "\n";
