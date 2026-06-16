#!/bin/bash

# script that changes existing cluster name to a new cluster name
# run as 'mqm' user
# run script by typing command : $ ./change_cluster_parameter.sh $QMGR $CLUSNAME   ----> where parameter $CLUSNAME is the NEW NAME of the cluster

# queue manager variable
QMGR=$1
CLUSNAME=$2

# test if variable is defined; display error if not
if [ -z "$QMGR" ]; then
    echo "Error: Queue manager is not defined."
    exit 1
elif [ -z "$CLUSNAME" ]; then
    echo "Error: Cluster name is missing."
    exit 1
fi

# if output directory does not exist, create it
if [ ! -d /tmp/gabi ]; then
    mkdir -p /tmp/gabi
fi

# list local queues that are in cluster
echo "DIS QL (*) WHERE (CLUSTER NE '')" | runmqsc "${QMGR}" | grep "QUEUE(" | sed 's/.*QUEUE(\([^)]*\)).*/\1/'  > /tmp/gabi/queue_list.txt

# check if output file has content
if [[ ! -s "/tmp/gabi/queue_list.txt" ]]; then
    echo "Output file is empty - no cluster local queue found!"
    exit 0
fi

#loop over queue list
while read ql; do
# change cluster to $CLUSNAME
echo "ALTER QL(${ql}) CLUSTER("${CLUSNAME}")" | runmqsc "${QMGR}" >> /tmp/gabi/cluster_change_output.txt
done < /tmp/gabi/queue_list.txt

# list local alias queues that are in cluster
echo "DIS QA (*) WHERE (CLUSTER NE '')" | runmqsc "${QMGR}" | grep "QUEUE(" | sed 's/.*QUEUE(\([^)]*\)).*/\1/'  >> /tmp/gabi/queue_list.txt

# check if output file has content
if [[ ! -s "/tmp/gabi/queue_list.txt" ]]; then
    echo "Output file is empty - no cluster alias queue found!"
    exit 0
fi

#loop over queue list
while read qa; do
# change cluster to $CLUSNAME
echo "ALTER QA(${qa}) CLUSTER("${CLUSNAME}")" | runmqsc "${QMGR}" >> /tmp/gabi/cluster_change_output.txt
done < /tmp/gabi/queue_list.txt

# remove files
rm /tmp/gabi/cluster_change_output.txt
