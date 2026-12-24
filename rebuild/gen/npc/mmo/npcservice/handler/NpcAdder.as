// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.handler
{
   import flash.display.DisplayObject;
   import flash.geom.Point;
   import mmo.npcservice.npc.Npc;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneManager;
   
   public class NpcAdder
   {
      
      private static var _instance:NpcAdder;
      
      public function NpcAdder()
      {
         super();
      }
      
      public static function get instance() : NpcAdder
      {
         if(_instance == null)
         {
            _instance = new NpcAdder();
         }
         return _instance;
      }
      
      public function addNpc(param1:Npc, param2:Number = Infinity, param3:Number = Infinity) : void
      {
         var _loc6_:SceneBase = null;
         var _loc4_:Point = new Point();
         if(param2 == Number.POSITIVE_INFINITY || param3 == Number.POSITIVE_INFINITY)
         {
            _loc4_ = this.getDefaultPoint(param1.id);
         }
         else
         {
            _loc4_.x = param2;
            _loc4_.y = param3;
         }
         var _loc5_:String = "npc" + param1.id;
         if(this.getNpc(_loc5_) == null)
         {
            _loc6_ = SceneManager.getInstance().loadedSceneInfo.scene;
            _loc6_.container.addChild(param1);
            param1.name = _loc5_;
         }
         else
         {
            param1 = this.getNpc(_loc5_) as Npc;
         }
         param1.x = _loc4_.x;
         param1.y = _loc4_.y;
         param1.visible = true;
      }
      
      public function getNpc(param1:String) : DisplayObject
      {
         return SceneManager.getInstance().loadedSceneInfo.scene.container.getChildByName(param1);
      }
      
      private function getDefaultPoint(param1:int) : Point
      {
         var _loc2_:Point = new Point();
         _loc2_.x = NpcManager.instance.currnetSceneNpc.getValue(param1).x;
         _loc2_.y = NpcManager.instance.currnetSceneNpc.getValue(param1).y;
         return _loc2_;
      }
      
      public function removeNpc(param1:Npc) : void
      {
         param1.visible = true;
      }
   }
}

