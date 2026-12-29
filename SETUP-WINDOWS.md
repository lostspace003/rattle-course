# Set up on Windows

Want pictures and a check after every step? Open the [setup guide](Setup%20guide.pdf).

1. **Check your memory.** Task Manager > Performance > Memory should show 16 GB or more.

2. **Install Ubuntu.** Open PowerShell as administrator and run the line below. Restart if Windows asks, then choose a user name and password for Ubuntu. It may already suggest a name: press Enter to keep it.
   ```powershell
   wsl --install -d Ubuntu-24.04
   ```

3. **Give Linux enough memory.** By default Linux gets only half of your memory. In PowerShell run:
   ```powershell
   notepad "$env:USERPROFILE\.wslconfig"
   ```
   Put these lines in the file and save it. If the file already has a `[wsl2]` part, change only the memory line.
   ```
   [wsl2]
   memory=12GB
   ```
   Then run `wsl --shutdown`. This closes every open Linux window, so save your work there first.

4. **Open Ubuntu** from the Start menu and follow "Set up" in the [README](README.md).
