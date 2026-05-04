function gsave(msg)
  system("git add .");
  % We add \" around the message so the shell sees it as one piece
  cmd = sprintf("git commit -m \"%s\"", msg);
  system(cmd);
  printf("Project saved to Git with message: %s\n", msg);
end
