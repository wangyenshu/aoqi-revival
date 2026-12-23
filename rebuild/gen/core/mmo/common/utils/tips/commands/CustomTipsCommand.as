// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.commands
{
   import flash.display.Sprite;
   import mmo.common.utils.tips.TipsInfoCustom;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class CustomTipsCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _content:Object;
      
      private var _isCancel:Boolean;
      
      public function CustomTipsCommand()
      {
         super();
         this._isCancel = false;
      }
      
      override public function execute(param1:Object) : void
      {
         this._content = param1;
         var _loc2_:TipsInfoCustom = param1["info"] as TipsInfoCustom;
         if(_loc2_.tips is Sprite)
         {
            Sprite(_loc2_.tips).mouseChildren = false;
            Sprite(_loc2_.tips).mouseEnabled = false;
         }
         this._content["tips"] = _loc2_.tips;
         this.succeed(this._content);
         this._content = null;
      }
      
      override public function cancel() : void
      {
         this._isCancel = true;
         this._content = null;
         super.cancel();
      }
   }
}

