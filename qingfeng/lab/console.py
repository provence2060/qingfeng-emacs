"""Read one UTF-8 hex frame per submission; keep the experiment's globals."""
import sys
import traceback


def run(stream, prompt):
    scope = {"__name__": "__main__"}
    for line in stream:
        try:
            text = bytes.fromhex(line).decode("utf-8")
            try:
                expression = compile(text, "<experiment>", "eval")
            except SyntaxError:
                exec(compile(text, "<experiment>", "exec"), scope)
            else:
                value = eval(expression, scope)
                if value is not None:
                    print(repr(value))
        except Exception:
            traceback.print_exc(limit=-4)
        print(prompt, end="", flush=True)


run(sys.stdin, sys.argv[1])
