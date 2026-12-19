def valid_check:
  (.name | type == "string" and length > 0)
  and (.required | type == "boolean")
  and (.status == "passed" or .status == "pending" or .status == "failed");

if (.checks | type) != "array" then
  error("Expected an array of release checks")
elif any(.checks[]; valid_check | not) then
  error("Invalid check: expected a name, a status, and a required flag")
elif all(.checks[]; .required | not) then
  error("The checklist must have at least one required check")
else
  [.checks[] | select(.required and .status != "passed")] as $blocked
  | if ($blocked | length) == 0 then
      "Release ready"
    else
      ("Release blocked:\n" + ($blocked | map(" - \(.name): \(.status)") | join("\n")) + "\n")
      | halt_error(1)
    end
end
