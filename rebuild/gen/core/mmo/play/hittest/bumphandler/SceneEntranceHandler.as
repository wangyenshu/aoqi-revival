// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.hittest.bumphandler
{
   import mmo.play.scene.SceneManager;
   
   public class SceneEntranceHandler implements IBumpHandler
   {
      
      private var _onHitBump:Function;
      
      private var _sceneName:String;
      
      private var _locationName:String;
      
      public function SceneEntranceHandler(param1:String, param2:String = "default", param3:Function = null)
      {
         super();
         this._sceneName = param1;
         this._locationName = param2;
         this._onHitBump = param3;
      }
      
      final public function get sceneName() : String
      {
         return this._sceneName;
      }
      
      final public function get locationName() : String
      {
         return this._locationName;
      }
      
      public function dispose() : void
      {
         this._onHitBump = null;
      }
      
      public function handleBump() : void
      {
         if(this._onHitBump != null)
         {
            this._onHitBump.apply(null,[this._sceneName,this._locationName]);
         }
         else
         {
            SceneManager.getInstance().loadScene(this._sceneName,this._locationName,false,true);
         }
      }
   }
}

