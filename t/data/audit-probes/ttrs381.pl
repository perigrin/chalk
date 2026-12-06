use constant NAME => "n"; print __PACKAGE__->can("NAME") ? "c" : "n", main->can("NAME")->(), defined &NAME ? "d" : "u", "\n";
