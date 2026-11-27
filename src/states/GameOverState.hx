package states;

class GameOverState extends BasePostBattleState
{
	public function new(bossId:String)
	{
		super(bossId, "assets/costumes/gameOver.png", "assets/sounds/gameOver.ogg");
	}
}
