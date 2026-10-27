# Task 1 - Ec2

There 5 ec2 instances getting created with this module, we can increase as many as, instances come from map object in tf.vars file. All instances have different configurations(volume,volumetype, size etc)

For this task we can use ssh keys generated locally, but i would recommend to iam access, and only one ssh key (admin) protected  in secrets manager

I chose to protect (accidentall termination) bastion node, only so that any access to private network is protected. using disable api termination can protect instance termination from UI as well. Lifecycle policy ensures deletion doesnot happen even if there is a code change in terraform(which may sometimes force to creation new instance)


# task 2 - state locking

Without a central statefile, the teams with independent code development will cause unwanted resource creations, conflicts, duplication, no tracking of resources and deletions. Nothing locks state modifications and which ever state file is written in the last wins

with the state lock, pipeline or user when do terraform plan/apply they have to wait to acquire/release the state lock from dynamo db. If a second user applies the terraform when the state is locked, they get error in acquiring state lock"

NoTE: Although the dynamo db table is added in this code, it is actually deprecated