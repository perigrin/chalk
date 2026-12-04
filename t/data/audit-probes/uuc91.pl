sub f { wantarray ? "l" : "s" } print f(), scalar(f()), "" . f(), (f())[0], [f()]->[0], "@{[f()]}", "\n";
