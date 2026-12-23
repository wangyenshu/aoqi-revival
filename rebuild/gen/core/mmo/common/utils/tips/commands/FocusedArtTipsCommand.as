// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.commands
{
   import mmo.common.utils.tips.TipsInfoFocusedArt;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class FocusedArtTipsCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _content:Object;
      
      private var _isCancel:Boolean;
      
      public function FocusedArtTipsCommand()
      {
         super();
         this._isCancel = false;
      }
      
      override public function execute(param1:Object) : void
      {
         this._content = param1;
         var _loc2_:TipsInfoFocusedArt = param1["info"] as TipsInfoFocusedArt;
         this._content["tips"] = _loc2_.tips;
         this.succeed(this._content);
      }
      
      override public function cancel() : void
      {
         this._isCancel = true;
         this._content = null;
         super.cancel();
      }
   }
}

