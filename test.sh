DIR=/tmp/$UNI_USER/bw-sim
UNI=$UNI_USER@$UNI_HOST

ssh $UNI "mkdir -p $DIR"
rsync -a src tb sim $UNI:$DIR/
ssh $UNI "bash -lc 'module load QuestaSim/2025.3 && cd $DIR/sim && vsim -c -do run.do'"
