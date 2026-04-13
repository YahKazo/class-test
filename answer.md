The vulnerabillity in this contract is reentrancy

now reenetrancy is when an attacker exploit a contract which makes an external call before updatng its own state. now during that call the attacker calls back into this vulnerable contract again and again and again draining it's funds.

Exploit flow:
 Attacker deposits a small amount
 Calls withdraw → vault sends ETH → triggers attacker's receive()
receive() calls withdraw again — balance hasn't been deducted yet
Repeats until vault is drained
