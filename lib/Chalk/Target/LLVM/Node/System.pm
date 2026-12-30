# ABOUTME: Chalk::Target::LLVM::Node's op classes, one per LLVM op, each printing its own
# ABOUTME: line of .ll (to_ll): the program's world: %ENV, print, exit, END blocks, files and the directory.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

class Chalk::Target::LLVM::Node::FtDir :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_ftdir') } }
class Chalk::Target::LLVM::Node::FtFile :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_ftfile') } }
class Chalk::Target::LLVM::Node::FtExec :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_fteexec') } }
class Chalk::Target::LLVM::Node::FtIs :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_ftis') } }
class Chalk::Target::LLVM::Node::FtSize :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call(q{%Slot @t2_ftsize}) } }
class Chalk::Target::LLVM::Node::Time :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->name . ' = call i64 @t2_time()' } }
# A CALL OF A C FUNCTION (Chalk::Native): its integer read into a %Slot's Int;
# a %Slot as it is; a C string as a string, NULL as undef; none (void) as undef.
class Chalk::Target::LLVM::Node::NativeCall :isa(Chalk::Target::LLVM::Node) {
    method to_ll () {
        my ( $nm, %a ) = ( $self->name, $self->attr->%* );
        # (an integer argument an i64, truncated to its C type; a %Slot as it is;
        # a C string (i8*) the %Slot's string, NUL-terminated)
        my @in = $self->inputs->@*;
        my $pre = join '', map {
            $a{args}[$_] eq 'i8*'
                ? "$nm.s$_ = call %Str \@t2_slot_str(%Slot " . $in[$_]->name . ")\n  $nm.a$_ = call i8* \@t2_cstr(%Str $nm.s$_)\n  "
                : "$nm.a$_ = trunc i64 " . $in[$_]->name . " to $a{args}[$_]\n  "
        } grep { $a{args}[$_] ne '%Slot' } 0 .. $#in;
        my $args = join ', ', map { $a{args}[$_] eq '%Slot' ? "%Slot " . $in[$_]->name : "$a{args}[$_] $nm.a$_" } 0 .. $#in;
        # (the C strings made for it, given up once its answer is read)
        my $done = join '', map { "\n  call void \@t2_free(i8* $nm.a$_)\n  call void \@t2_drop_read(%Str $nm.s$_, %Slot " . $in[$_]->name . ')' }
            grep { $a{args}[$_] eq 'i8*' } 0 .. $#in;
        return "$pre$nm = call %Slot \@$a{c}($args)$done" if $a{ll} eq '%Slot';
        return "${pre}call void \@$a{c}($args)\n  $nm = call %Slot \@t2_slot(i8 0, i64 0)$done" if $a{ll} eq 'void';   # (undef)
        return "$pre$nm.r = call i8* \@$a{c}($args)\n  $nm = call %Slot \@t2_box_cstr(i8* $nm.r)$done" if $a{ll} eq 'i8*';   # (NULL undef)
        return "$pre$nm.r = call $a{ll} \@$a{c}($args)\n  $nm.x = $a{ext} $a{ll} $nm.r to i64\n  $nm = call %Slot \@t2_box_i64(i64 $nm.x)$done";
    }
}
class Chalk::Target::LLVM::Node::Chdir :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_chdir') } }
class Chalk::Target::LLVM::Node::Mkdir :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_mkdir') } }
class Chalk::Target::LLVM::Node::Print :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->_void( '@t2_' . ( ( $self->attr->{fd} // 1 ) == 2 ? 'eprint' : 'print' ) ) }
}
class Chalk::Target::LLVM::Node::Exit :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_void( $self->attr->{in_sub} ? '@t2_exit_sub' : '@t2_exit' ) } }
class Chalk::Target::LLVM::Node::EndsReadLocal :isa(Chalk::Target::LLVM::Node) { method to_ll () { 'store i1 1, i1* @t2_ends_read_local' } }
class Chalk::Target::LLVM::Node::AtExit :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { 'call void @t2_atexit(void ()* ' . $self->attr->{fn} . ')' }
}
# A STOP AT RUN TIME (exit 255, the message to STDERR) where a condition T2
# cannot answer at build time fails: refused there, never answered wrong.
class Chalk::Target::LLVM::Node::StopUnless :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_void('@t2_stop_unless') } }
# (CHALK_T2_CHECK_TYPES: a value of a kind that its node's type does not have)
class Chalk::Target::LLVM::Node::CheckType :isa(Chalk::Target::LLVM::Node) {
    method to_ll () {
        my %a = $self->attr->%*;
        return 'call void @t2_check_type(' . $self->_args( $self->inputs->@* ) . ", i32 $a{kinds}, " . $self->_cstr( $a{msg}, $a{id} ) . ')';
    }
}
class Chalk::Target::LLVM::Node::RunEnds :isa(Chalk::Target::LLVM::Node) { method to_ll () { 'call void @t2_finish()' } }
# $?: read, and stored.
class Chalk::Target::LLVM::Node::Status    :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_status_slot') } }
class Chalk::Target::LLVM::Node::SetStatus :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_void('@t2_set_status') } }
# $!'s number (its message is Chalk::Impl::OS_ERROR's FETCH).
class Chalk::Target::LLVM::Node::Errno     :isa(Chalk::Target::LLVM::Node) { method to_ll () { my $n = $self->name; "$n.e = call i32 \@t2_errno()\n  $n = sext i32 $n.e to i64" } }

# IN-MEMORY HANDLES (t2_fh_*): a handle is a %Slot, undef where none is open.
class Chalk::Target::LLVM::Node::FhROpen :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_fh_ropen') } }
class Chalk::Target::LLVM::Node::FhFOpen :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Slot @t2_fh_fopen(' . $self->_args($self->inputs->@*) . ', i32 ' . $self->attr->{flags} . ')' }
}
class Chalk::Target::LLVM::Node::FhPath :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_fh_path') } }
class Chalk::Target::LLVM::Node::FhFROpen :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call(q{%Slot @t2_fh_fropen}) } }
class Chalk::Target::LLVM::Node::FhOpened :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call(q{%Slot @t2_fh_opened}) } }
class Chalk::Target::LLVM::Node::FhWOpen :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Slot @t2_fh_wopen(' . $self->_args($self->inputs->@*) . ', i1 ' . ( $self->attr->{trunc} ? 1 : 0 ) . ')' }
}
class Chalk::Target::LLVM::Node::FhData :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_fh_data') } }
class Chalk::Target::LLVM::Node::FhReadline :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_fh_readline') } }
class Chalk::Target::LLVM::Node::FhReadlines :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Array* @t2_fh_readlines') } }
# A HANDLE THAT MAY BE NONE: perl's die where it is.
class Chalk::Target::LLVM::Node::FhCheck :isa(Chalk::Target::LLVM::Node) {
    method to_ll () {
        my %a = $self->attr->%*;
        return 'call void @t2_fh_check(' . $self->_args($self->inputs->@*) . ", i1 $a{strict}, i1 $a{prints}, " . $self->_cstr($a{msg}, $a{id}) . ')';
    }
}
class Chalk::Target::LLVM::Node::FhEof :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('i1 @t2_fh_eof') } }
class Chalk::Target::LLVM::Node::FhClose :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('i1 @t2_fh_close') } }
class Chalk::Target::LLVM::Node::FhPrint :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('i1 @t2_fh_print') } }
class Chalk::Target::LLVM::Node::PrintSel :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('i1 @t2_print_sel') } }
class Chalk::Target::LLVM::Node::FhSelect :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Slot @t2_select_fh(' . $self->_args($self->inputs->@*) . ', i1 ' . ( $self->attr->{used} ? 1 : 0 ) . ')' }
}
class Chalk::Target::LLVM::Node::SelectName :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Slot @t2_select_name(' . $self->_args($self->inputs->@*) . ', i1 ' . ( $self->attr->{used} ? 1 : 0 ) . ')' }
}

class Chalk::Target::LLVM::Node::Glob :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Array* @t2_glob') } }

class Chalk::Target::LLVM::Node::Qx :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_qx') } }

class Chalk::Target::LLVM::Node::LocalTime :isa(Chalk::Target::LLVM::Node) {
    method to_ll () {
        my $fn = $self->type eq '%Str' ? '%Str @t2_localtime_str' : '%Array* @t2_localtime_list';
        return $self->name . " = call $fn(" . $self->_args($self->inputs->@*) . ')';
    }
}

1;
