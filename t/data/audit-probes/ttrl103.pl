sub w { wantarray ? "l" : "s" } print w(), scalar(w()), "" . w(), [w()]->[0], (w())[0], "\n";
