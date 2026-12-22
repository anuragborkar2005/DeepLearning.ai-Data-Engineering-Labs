## IMPORTANT: General instructions for Vocareum Labs

Welcome to this Vocareum Lab! Here, you are provided a VS Code environment as well as your own student AWS account to practice what you've learned so far. You will need to spin up the AWS resources **before** you work on the exercises. Otherwise, you will run into errors when accessing AWS via the Terminal or Python. To do this, please follow the steps below:

1. Press the `Start Lab` button on the upper right of the page:

<br>
<p align="center">
  <img src="./images/readme/start_lab.png" alt="start_lab">
</p>
<br>

2. Check that the AWS button on the upper left turns from red to yellow. That tells you that the AWS environment is being built. If it stays at red, please visit this [troubleshooting topic in the DeepLearning.AI Forum](https://community.deeplearning.ai/t/troubleshooting-aws-lab-access-database-issues/889154). **Please do not move on to the next step if the button is still red.**

<br>
<p align="center">
  <img src="./images/readme/aws_yellow.png" alt="aws_yellow">
</p>
<br>

3. Please wait for the AWS button to turn from yellow to green. This usually takes less than 10 minutes but can be a bit longer depending on the lab and current platform demand.<br>
**Note:** It is normal for the lab timer on the upper right to start counting down even before the AWS button turns green. Rest assured that you will still have enough time to complete the lab.

<br>
<p align="center">
  <img src="./images/readme/aws_green.png" alt="aws_green">
</p>
<br>

4. The AWS environment should now be ready when the AWS button turns green. You will see a new `AWS Details` panel on the right. **Do not minimize that yet**. If you accidentally closed it, you can reopen it with the `Show` > `Details-Submission` button beside the `Reset` button on the upper right.

<br>
<p align="center">
  <img src="./images/readme/aws_details_show.png" alt="aws_details_show" width=300px>
</p>
<br>

5. Open a new terminal and type this command: 

   ```bash
   bash scripts/aws_files_checker.sh
   ```
   
   You can find the terminal on the menu bar on the upper left. Select `Terminal` > `New Terminal`.
   <br>
   <p align="center">
     <img src="./images/readme/vscode_terminal.png" alt="vscode_terminal">
   </p>
   <br>
   
   _**IMPORTANT NOTE**: The usual keyboard shortcut for paste (`Ctrl/Cmd + V`) will not work in the terminal of this lab environment. Please see the alternative shortcut for your OS and browser [here](https://help.vocareum.com/en/articles/11559962-vs-code-in-vocareum-clipboard-paste-shortcuts)._

   <br>
   If you see an output like below, it means that the AWS credentials are properly set up in your workspace and you can move on to step 6. Otherwise, click the collapsible markdown below:
   
   <br>
   <p align="center">
     <img src="./images/readme/aws_checker_out.png" alt="aws_checker_out">
   </p>
   <br>

   <details>
   <summary><strong>CLICK HERE if you got a different output</strong></summary>
   <ul style="padding: 10px; border: 1px solid; border-radius: 6px; margin-top: 5px; width: 95%;">
      <br>
      The <code>aws_files_checker</code> detected that there are missing AWS CLI files. Without these, you will get AWS access errors in the exercise. This happens sometimes in Vocareum and you can easily fix it. The script should open a file in a new tab in your workspace called <i>credentials</i>. Click the AWS CLI <b>Show</b> button on the Details panel on the right.
        <br>
        <br>
        <p align="center">
          <img src="./images/readme/aws_cli_show.png" alt="aws_cli_show">
        </p>
        <br>
        <br>
      If the AWS button is green, this will show the aws access key id, secret access key, and session id. Simply copy all the contents of that window to the credentials file and save it. 
        <br>
        <br>
        <p align="center">
          <img src="./images/readme/copy_aws_details.png" alt="copy_aws_details">
        </p>
        <br>
      Run <code>bash scripts/aws_files_checker.sh</code> again and you should see the expected output. If you think you made a mistake in copy pasting it, you can run another script to visually inspect it: <code>bash scripts/open_aws_files.sh</code>. You should see that <code>config</code> contains the region (us-east-1), while <code>credentials</code> contains the key id, secret access key, and session token.
      
      <br>
      Close the credentials file and minimize the AWS Details panel on the right.
   </details>
   <br>

6. You can minimize the AWS Details panel using the `_` button on the upper right to have more space. 

<br>
<p align="center">
  <img src="./images/readme/sidepanel_minimize.png" alt="sidepanel_minimize" width=300px>
</p>
<br>

7. On the File Explorer on the left, click on [C1_W2_Assignment.md](./C1_W2_Assignment.md) and follow the instructions there.

<br>
<p align="center">
  <img src="./images/readme/select_lab.png" alt="select_lab">
</p>
<br>
