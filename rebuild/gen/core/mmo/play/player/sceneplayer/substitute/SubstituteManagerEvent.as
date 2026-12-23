// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.sceneplayer.substitute
{
   import flash.events.Event;
   import mmo.play.player.sceneplayer.ScenePlayer;
   
   public class SubstituteManagerEvent extends Event
   {
      
      public static const onApplyed:String = "onApplyed";
      
      public static const onCleared:String = "onCleared";
      
      public var player:ScenePlayer;
      
      public var avatar:String;
      
      public function SubstituteManagerEvent(param1:String, param2:ScenePlayer, param3:String, param4:Boolean = false, param5:Boolean = false)
      {
         super(param1,param4,param5);
         this.player = param2;
         this.avatar = param3;
      }
   }
}

