# ABOUTME: Chalk::Target::LLVM::Node's op classes, one per LLVM op, each printing its own
# ABOUTME: line of .ll (to_ll): calls, code values and their captured cells, the call's context, die and eval frames, caller.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

class Chalk::Target::LLVM::Node::Call :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->_call('%Slot ' . $self->attr->{fn}) }
}
class Chalk::Target::LLVM::Node::Die :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_void('@t2_die') } }
class Chalk::Target::LLVM::Node::DieMsg :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_die_msg') } }
# warn of a message and its site (" at FILE line N.\n"): its __WARN__ handler called with it, else STDERR; 1.
class Chalk::Target::LLVM::Node::Warn :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_warn') } }
# a die's message after its __DIE__ handler: the handler's own where it died.
class Chalk::Target::LLVM::Node::DieHook :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_die_hook') } }
class Chalk::Target::LLVM::Node::DieUnwind :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_void('@t2_die_unwind') } }
class Chalk::Target::LLVM::Node::SetErr :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_void('@t2_set_err') } }
# a die of what may be a reference: $@'s value, stored; up the calls; uncaught
class Chalk::Target::LLVM::Node::DieValue :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_die_value') } }
class Chalk::Target::LLVM::Node::SetErrSlot :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_void('@t2_set_err_slot') } }
class Chalk::Target::LLVM::Node::DieUnwindSlot :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_void('@t2_die_unwind_slot') } }
class Chalk::Target::LLVM::Node::DieSlot :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_void('@t2_die_slot') } }
class Chalk::Target::LLVM::Node::EvalEnter :isa(Chalk::Target::LLVM::Node) { method to_ll () { 'call void @t2_eval_enter()' } }
class Chalk::Target::LLVM::Node::EvalLeave :isa(Chalk::Target::LLVM::Node) { method to_ll () { 'call void @t2_eval_leave()' } }
class Chalk::Target::LLVM::Node::ClearDying :isa(Chalk::Target::LLVM::Node) { method to_ll () { 'store i1 0, i1* @t2_dying' } }
class Chalk::Target::LLVM::Node::IsDying :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->name . ' = load i1, i1* @t2_dying' } }
class Chalk::Target::LLVM::Node::EnvNew :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot** @t2_env_new') } }
class Chalk::Target::LLVM::Node::EnvSet :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_void('@t2_env_set') } }
class Chalk::Target::LLVM::Node::EnvGet :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot* @t2_env_get') } }
class Chalk::Target::LLVM::Node::CodeNew :isa(Chalk::Target::LLVM::Node) {
    method to_ll () {
        # (`once`: an anonymous sub closing over nothing, one code value)
        return $self->name . ' = call %Slot @t2_code_' . ( $self->attr->{once} ? 'once' : 'new' ) . '(i8* bitcast (%Slot (%Array*, %Slot**)* ' . $self->attr->{fn} . '_cw to i8*), '
            . $self->_args($self->inputs->@*) . ')';
    }
}
class Chalk::Target::LLVM::Node::CallAt :isa(Chalk::Target::LLVM::Node) {   # where a code value is called, for its arity's die
    method to_ll () { 'store %Str ' . $self->inputs->[0]->name . ', %Str* @t2_call_at' }
}
class Chalk::Target::LLVM::Node::SelfOk :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call i1 @t2_self_ok(' . $self->_args($self->inputs->@*) . ', i1 ' . $self->attr->{whole} . ')' }
}
class Chalk::Target::LLVM::Node::CallCode :isa(Chalk::Target::LLVM::Node) {
    method to_ll () {
        my ($nm, @in) = ($self->name, $self->inputs->@*);
        return "$nm.e = call %Slot** \@t2_code_env(%Slot " . $in[0]->name . ")\n  $nm.p = call i8* \@t2_code_fn(%Slot " . $in[0]->name
            . ")\n  $nm.f = bitcast i8* $nm.p to %Slot (%Array*, %Slot**)*\n  $nm = call %Slot $nm.f(%Array* " . $in[1]->name . ", %Slot** $nm.e)";
    }
}
class Chalk::Target::LLVM::Node::SaveArgs :isa(Chalk::Target::LLVM::Node) { method to_ll () { 'call void @t2_save_args(i32 %argc, i8** %argv)' } }
class Chalk::Target::LLVM::Node::GetWant :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->name . ' = load i1, i1* @t2_want' } }
class Chalk::Target::LLVM::Node::SetWant :isa(Chalk::Target::LLVM::Node) {
    # (and void, perl's third context: its second input, else not void)
    method to_ll () {
        my $v = $self->inputs->[1];
        return 'store i1 ' . $self->inputs->[0]->name . ', i1* @t2_want' . "\n  store i1 " . ( $v ? $v->name : '0' ) . ', i1* @t2_void';
    }
}
class Chalk::Target::LLVM::Node::GetVoid :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->name . ' = load i1, i1* @t2_void' } }
class Chalk::Target::LLVM::Node::Argv :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->name . ' = call %Array* @t2_argv()' } }
class Chalk::Target::LLVM::Node::CodeOfFn :isa(Chalk::Target::LLVM::Node) {
    method to_ll () {
        return $self->name . ' = call %Slot @t2_code_make(i8* bitcast (%Slot (%Array*, %Slot**)* @t2_stash_tramp to i8*), %Slot** bitcast (%Slot (%Array*)* '
            . $self->attr->{fn} . '_w to %Slot**))';
    }
}
# a named sub's one code value (`\&f`), the one can("f") hands back: by its wrapper.
class Chalk::Target::LLVM::Node::CodeNamed :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Slot @t2_code_named(i8* bitcast (%Slot (%Array*)* ' . $self->attr->{fn} . '_w to i8*))' }
}
class Chalk::Target::LLVM::Node::FramePush :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_void('@t2_frame_push') } }
class Chalk::Target::LLVM::Node::FramePop :isa(Chalk::Target::LLVM::Node) { method to_ll () { 'call void @t2_frame_pop()' } }
class Chalk::Target::LLVM::Node::Caller :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Array* @t2_caller') } }
class Chalk::Target::LLVM::Node::CallerPkg :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_caller_pkg') } }

1;
