// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.common.helper
{
   import com.adobe.utils.StringUtil;
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import com.fairygui.event.GTouchEvent;
   import com.greensock.TweenLite;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.FrameLabel;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import mmo.common.DisplayUtil;
   import mmo.common.Loading;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   import mmo.common.aoqi.reward.ActReward;
   import mmo.common.dialog.NewDialog;
   import mmo.common.loop.LoopIconUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.common.utils.tips.TipsType;
   import mmo.config.ConfigReader;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.IAlbumAvatarProxy;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.avatar.SkinPosInfo;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.commonhud.CommonHUDEvent;
   import mmo.interfaces.commonhud.CommonHUDEventDispatcher;
   import mmo.interfaces.commonhud.ICommonHud;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.ClothesSuit;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.interfaces.npc.INpcService;
   import mmo.interfaces.npc.NpcServiceEvent;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.strengthencombo.IStrengthenComboService;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.loader.Loader;
   import mmo.loader.LoaderContainer;
   import mmo.loader.SceneDomain;
   import mmo.play.globalfunctions.forSvc;

   public function InnerActPartOther() : *
   {
      return null;
   }
}
