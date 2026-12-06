use constant DEBUG => 0; use constant NAME => "n"; print "d" if DEBUG; print NAME, NAME . "x", "@{[ NAME ]}", __PACKAGE__->can("NAME") ? "c" : "n", "\n";
