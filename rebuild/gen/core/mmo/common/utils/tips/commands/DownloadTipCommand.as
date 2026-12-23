// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.commands
{
   import flash.display.Sprite;
   import flash.utils.getDefinitionByName;
   import mmo.common.utils.tips.TipsInfo;
   import mmo.common.utils.tips.TipsInfoComplex;
   import mmo.common.utils.tips.custom.CustomTipsFactory;
   import mmo.interfaces.tips.ITipsView;
   import mmo.interfaces.tips.ITipsViewComplex;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class DownloadTipCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _content:Object;
      
      public function DownloadTipCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         var _loc5_:ITipsView = null;
         this._content = param1;
         var _loc2_:TipsInfo = param1.info as TipsInfo;
         var _loc3_:Class = getDefinitionByName(_loc2_.resClassName) as Class;
         if(_loc3_ == null)
         {
            throw new Error("No definition for class: " + _loc2_.resClassName);
         }
         var _loc4_:Class = CustomTipsFactory.instance.getTipsClsByKey(_loc2_.customClassTipsKey);
         if(_loc4_ == null)
         {
            _loc5_ = new _loc3_() as ITipsView;
         }
         else
         {
            _loc5_ = new _loc4_() as ITipsView;
            _loc5_.setTipsRes(new _loc3_() as Sprite);
         }
         this._content.tips = _loc5_;
         _loc5_.setMessage(_loc2_.message);
         if(!_loc2_.usingHtmlColor)
         {
            _loc5_.setTitleColor(_loc2_.titleColor);
         }
         if(_loc2_ is TipsInfoComplex)
         {
            (_loc5_ as ITipsViewComplex).setMessageContent((_loc2_ as TipsInfoComplex).messageContent);
         }
         this.succeed(this._content);
      }
      
      override public function cancel() : void
      {
         this._content = null;
         super.cancel();
      }
   }
}

