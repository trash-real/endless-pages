@abstract
class_name EnemyBrain
extends EnemyComponent
## Makes every decision for an enemy. Every enemy has a custom EnemyBrain.
##
## It has the enemy's custom [StateMachine] and turns components on/off with set_wanted().
