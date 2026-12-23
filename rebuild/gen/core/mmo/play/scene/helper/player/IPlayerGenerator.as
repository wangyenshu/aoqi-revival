// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.helper.player
{
   import flash.utils.Dictionary;
   import mmo.play.player.sceneplayer.PlayerBase;
   import mmo.socketserver.data.User;
   
   public interface IPlayerGenerator
   {
      
      function getForbiddenAction() : Dictionary;
      
      function generatePlayer(param1:String, param2:User, param3:int, param4:int) : PlayerBase;
   }
}

