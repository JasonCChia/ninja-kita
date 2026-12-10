package GameUI.AsUILogic.UI_FightResult
{
   import Battle._vu184;
   import Common.API;
   import Common.BaseUI._qh4440;
   import Common.BaseUI._sh830;
   import Common.BaseUI._th143;
   import Common.BaseUI._yi4140;
   import Common.ClientCommand._xj843;
   import Common.Define._np3938;
   import Common.MessageID._ek3774;
   import Common.MessageID._wk5238;
   import Common._ff2940;
   import GameUI.AsUILogic._ec1045;
   import GameUI._lf5352;
   import flash.display.Sprite;
   import flash.display.DisplayObject;
   import flash.geom.Point;
   import flash.utils.getQualifiedClassName;
   import flash.events.MouseEvent;
   import flash.geom.Rectangle;
   import org.aswing.JButton;
   import org.aswing.JPanel;
   import org.aswing.event.AWEvent;
   import org.aswing.ext.MultilineLabel;
   
   public class UI_FightResult extends _qh4440
   {
      
      private static var _self:UI_FightResult;
      
      public static const FIGHT_LOGTYPE_COMPETE_NORMAL:int = 0;
      
      public static const FIGHT_LOGTYPE_COMPETE_BOSS:int = 1;
      
      public static const FIGHT_LOGTYPE_COMPETE_ROLL:int = 2;
      
      public static const FIGHT_LOGTYPE_COMPETE_BACKATK:int = 3;
      
      public static const FIGHT_LOGTYPE_COMPETE_CAT:int = 4;
      
      public static const FIGHT_LOGTYPE_FIGHT_SGate:int = 0;
      
      public static const FIGHT_LOGTYPE_FIGHT_OUTCITY:int = 1;
      
      public var _fightResult:Object;
      
      private var _fightIng:Boolean = false;
      
      private var _sprit:Sprite;

      private var localClosePending:Boolean = false;

      private var localClosePointerDown:Boolean = false;
      
      public function UI_FightResult()
      {
         super(_ec1045.UI_FightResult);
      }
      
      public static function getInstance() : UI_FightResult
      {
         if(_self == null)
         {
            _self = new UI_FightResult();
         }
         return _self;
      }
      
      private function localCloseAction(event:AWEvent) : void
      {
         this._ax358(null);
      }

      // Same scoped frame-skin fallback as the tested task dialog fix.
      private function localClosePointer(event:MouseEvent) : void
      {
         var button:JButton = this._UI._ti3126("Btn_Close") as JButton;
         var point:Point = button.globalToLocal(new Point(event.stageX,event.stageY));
         var background:Boolean = getQualifiedClassName(event.target) == "Frame_activeBG";
         var owned:Boolean = this._qt5137 != null && this._qt5137.contains(event.target as DisplayObject);
         var inside:Boolean = point.x >= 0 && point.y >= 0 && point.x < button.getWidth() && point.y < button.getHeight();
         var eligible:Boolean = background && owned && inside && button.isVisible() && button.isEnabled();
         if(event.type == MouseEvent.MOUSE_DOWN)
         {
            this.localClosePointerDown = eligible;
            return;
         }
         var complete:Boolean = this.localClosePointerDown && eligible;
         this.localClosePointerDown = false;
         if(complete)
         {
            this._ax358(event);
         }
      }

      public function _ax358(param1:MouseEvent) : void
      {
         if(this.localClosePending || this._fightResult == null)
         {
            return;
         }
         this.localClosePending = true;
         var _loc5_:String = null;
         var _loc6_:Object = null;
         var _loc7_:String = null;
         var _loc2_:_lf5352 = API.UIManager._yl2750(_lf5352);
         if(_loc2_ != null)
         {
            _loc2_.Close(null);
         }
         var _loc3_:Object = new Object();
         _loc3_["reason"] = this._fightResult["0"];
         API.ClientCommand._mh1943(_np3938.CLENT_CUSTOMMSG_TOLLGATEMONSTERFIGHTEND,_loc3_);
         API.UIManager._bm4182(_ec1045.UI_FightResult);
         var _loc4_:int = API.GameData._nc1245("State");
         if(_loc4_ == 2)
         {
            API.UIManager._na3677(_ec1045.UI_RoleRelive,_sh830.DM_FRAMEUI,null,null,true);
         }
         API.UIManager._bm4182(_ec1045._df3711);
         if(this._fightResult["reason"] == _vu184.FIGHT_REASON_HOME_EGG_ROB)
         {
            if(this._fightResult["0"] == 0)
            {
               _loc5_ = API.LanguageManager.GetText("NHome_Sysinfo_107");
            }
            else if(this._fightResult["0"] == 1)
            {
               _loc6_ = API.ClientObjectFactory._yn3743(this._fightResult["1"]);
               _loc7_ = API.LanguageManager.GetText(_loc6_["Name"]);
               _loc5_ = API.LanguageManager.GetText("NHome_Sysinfo_106",[_loc7_]);
            }
            API.Alert._ix1107(_loc5_);
            API.UIManager._bm4182(_ec1045._ld3152);
         }
         else if(this._fightResult["reason"] == _vu184.FIGHT_REASON_BEAST || !this._ic5302())
         {
            API.CustomSever._pp4117(_ek3774.CLIENT_CUSTOM_TBEAST_FIGHT_END,new _ff2940());
         }
         else if(this._fightResult["reason"] == _vu184.FIGHT_REASON_HOME_EGG_CHUCK)
         {
            if(this._fightResult["0"] == 0)
            {
               _loc5_ = API.LanguageManager.GetText("lg_NHome_Sysinfo_117");
            }
            else if(this._fightResult["0"] == 1)
            {
               _loc5_ = API.LanguageManager.GetText("NHome_Sysinfo_108");
            }
            API.Alert._ix1107(_loc5_);
         }
      }
      
      private function _jl3520(param1:_xj843) : void
      {
         this._fightIng = true;
      }
      
      private function _bb2539(param1:Object) : void
      {
         if(!this._fightIng)
         {
            return;
         }
         param1["reason"] = API.BattleManager.FightObject["reason"];
         param1["ItemLeftChangeBlood"] = API.BattleManager.ItemLeftChangeBlood;
         param1["ItemRightChangeBlood"] = API.BattleManager.ItemRightChangeBlood;
         param1["ItemLeftDamage"] = API.BattleManager.ItemLeftDamage;
         param1["ItemRightDamage"] = API.BattleManager.ItemRightDamage;
         API.UIManager._bm4182(_ec1045.UI_FightResult);
         API.UIManager._na3677(_ec1045.UI_FightResult,_sh830.DM_FRAMEUI,[param1]);
         this._fightIng = false;
      }
      
      private function _dk3789(param1:MouseEvent) : void
      {
         if((param1.target as JButton).visible == false)
         {
            return;
         }
         var _loc2_:Object = API.BattleManager.FightObject;
         var _loc3_:String = API.LanguageManager.GetText(_loc2_["role"]["1"]["Name"]);
         var _loc4_:int = int(this._fightResult["0"]);
         API.UIManager._na3677(_ec1045.UI_ArenaMsgBoard,_sh830.DM_FRAMEUI,[_loc3_,_loc4_]);
      }
      
      override protected function onInitLogic() : void
      {
         super.onInitLogic();
         API.CustomSever._ib4278(_wk5238.SERVER_CUSTOM_DROP_LOOK,this._bb2539);
         API.ClientCommand._ul3211(_np3938.Client_Command_CallForGameFighting,this._jl3520);
      }
      
      override protected function onShowUI(param1:_th143) : void
      {
         super.onShowUI(param1);
         this.localClosePending = false;
         this.localClosePointerDown = false;
         this._fightResult = this._UI._cb2861[0];
         this._fu2521();
         this._bc4783();
         API.ClientEnableManager.ClientEnable(true,new Rectangle());
      }
      
      private function _yi5329() : void
      {
         LittleNinjasClient.RootObject.stage.removeEventListener(MouseEvent.MOUSE_DOWN,this.localClosePointer,true);
         LittleNinjasClient.RootObject.stage.removeEventListener(MouseEvent.CLICK,this.localClosePointer,true);
         (this._UI._ti3126("Btn_Close") as JButton).removeActionListener(this.localCloseAction);
         (this._UI._ti3126("Btn_Collection") as JButton).removeActionListener(this._tt4853);
         (this._UI._ti3126("Btn_Analyse") as JButton).removeActionListener(this._vb3184);
         (this._UI._ti3126("Btn_ShareFight") as JButton).removeActionListener(this._la1027);
         (this._UI._ti3126("Btn_UpAbility") as JButton).removeActionListener(this._nm1416);
         (this._UI._ti3126("Btn_Replay") as JButton).removeEventListener(MouseEvent.CLICK,this._jb5197);
         (this._UI._ti3126("Btn_MsgBoard") as JButton).removeEventListener(MouseEvent.CLICK,this._dk3789);
         (this._UI._ti3126("Btn_Close") as JButton).removeEventListener(MouseEvent.CLICK,this._ax358);
         API.EnterSystem._gr3757(this._UI._qt5137);
      }
      
      override protected function onHideUI(param1:_th143) : void
      {
         super.onHideUI(param1);
         this._yi5329();
         API.ViewTool.CleanDisplayContainer(this._sprit);
      }
      
      private function _qv2927(param1:int, param2:int, param3:int, param4:int, param5:int, param6:Boolean = false) : String
      {
         var _loc7_:String = "";
         if(param1 == 1)
         {
            if(param2 != 0)
            {
               if(param6)
               {
                  _loc7_ += API.LanguageManager.GetText("Common_FightRewardExpTotal",[" +" + param2]);
               }
               else
               {
                  _loc7_ += API.LanguageManager.GetText("Common_FightRewardExp",[" +" + param2]);
               }
            }
            if(param3 != 0)
            {
               if(_loc7_ == "")
               {
                  if(param6)
                  {
                     _loc7_ += API.LanguageManager.GetText("Common_FightRewardAddExpTotal",[" +" + param3]);
                  }
                  else
                  {
                     _loc7_ += API.LanguageManager.GetText("Common_FightRewardAddExp",[" +" + param3]);
                  }
               }
               else if(param6)
               {
                  _loc7_ += "  ,  " + API.LanguageManager.GetText("Common_FightRewardAddExpTotal",[" +" + param3]);
               }
               else
               {
                  _loc7_ += "  ,  " + API.LanguageManager.GetText("Common_FightRewardAddExp",[" +" + param3]);
               }
            }
            if(param4 != 0)
            {
               if(_loc7_ == "")
               {
                  _loc7_ += API.LanguageManager.GetText("Common_FightRewardStone",[" +" + param4]);
               }
               else
               {
                  _loc7_ += "  ,  " + API.LanguageManager.GetText("Common_FightRewardStone",[" +" + param4]);
               }
            }
            if(param5 != 0)
            {
               if(_loc7_ == "")
               {
                  _loc7_ += API.LanguageManager.GetText("Common_FightRewardGold",[" +" + param5]);
               }
               else
               {
                  _loc7_ += "  ,  " + API.LanguageManager.GetText("Common_FightRewardGold",[" +" + param5]);
               }
            }
         }
         return _loc7_;
      }
      
      private function _jb5197(param1:MouseEvent) : void
      {
         API.ClientCommand._mh1943(_np3938.Client_Command_GameFightingReplayClick,{});
         API.UIManager._bm4182(_ec1045.UI_FightResult);
         (API.UIManager._yl2750(_lf5352) as _lf5352)._dx339(null);
      }
      
      private function _tt4853(param1:AWEvent) : void
      {
         API.Alert._gl610(API.LanguageManager.GetText("Common_CollectionMsg"),2,this._rn5101,null);
      }
      
      private function _rm1773(param1:int, param2:Number, param3:int, param4:int) : String
      {
         var _loc5_:String = "";
         var _loc6_:int = API.GameData._nc1245("CompeteRank");
         if(param1 == 0)
         {
            if(param2 != 0)
            {
               _loc5_ += API.LanguageManager.GetText("Common_ArenaScore",[" " + param2.toString()]);
            }
            if(param3 != 0)
            {
               if(_loc5_ == "")
               {
                  _loc5_ += API.LanguageManager.GetText("Common_ArenaModel",[" +" + param3.toString()]);
               }
               else
               {
                  _loc5_ += "  ,  " + API.LanguageManager.GetText("Common_ArenaModel",[" +" + param3.toString()]);
               }
            }
            if(_loc6_ >= 2)
            {
               if(param4 > 0)
               {
                  _loc5_ += "<br>" + API.LanguageManager.GetText("Common_ArenaDownIndex",[param4]);
               }
            }
         }
         else
         {
            if(param2 != 0)
            {
               _loc5_ += API.LanguageManager.GetText("Common_ArenaScore",[" +" + param2.toString()]);
            }
            if(param3 != 0)
            {
               if(_loc5_ == "")
               {
                  _loc5_ += API.LanguageManager.GetText("Common_ArenaModel",[" +" + param3.toString()]);
               }
               else
               {
                  _loc5_ += "  ,  " + API.LanguageManager.GetText("Common_ArenaModel",[" +" + param3.toString()]);
               }
            }
            if(_loc6_ >= 2)
            {
               if(param4 >= 0)
               {
                  _loc5_ += "<br>" + API.LanguageManager.GetText("Common_ArenaUpIndex",[param4]);
               }
            }
         }
         return _loc5_;
      }
      
      private function _bc4783() : void
      {
         (this._UI._ti3126("Btn_Collection") as JButton).addActionListener(this._tt4853);
         (this._UI._ti3126("Btn_Analyse") as JButton).addActionListener(this._vb3184);
         (this._UI._ti3126("Btn_ShareFight") as JButton).addActionListener(this._la1027);
         (this._UI._ti3126("Btn_UpAbility") as JButton).addActionListener(this._nm1416);
         var _loc1_:JButton = this._UI._ti3126("Btn_Replay") as JButton;
         var _loc2_:JButton = this._UI._ti3126("Btn_MsgBoard") as JButton;
         var _loc3_:JButton = this._UI._ti3126("Btn_Close") as JButton;
         _loc1_.addEventListener(MouseEvent.CLICK,this._jb5197);
         _loc2_.addEventListener(MouseEvent.CLICK,this._dk3789);
         _loc3_.addEventListener(MouseEvent.CLICK,this._ax358);
         _loc3_.addActionListener(this.localCloseAction);
         LittleNinjasClient.RootObject.stage.addEventListener(MouseEvent.MOUSE_DOWN,this.localClosePointer,true);
         LittleNinjasClient.RootObject.stage.addEventListener(MouseEvent.CLICK,this.localClosePointer,true);
         var _loc4_:int = int(this._fightResult["reason"]);
         if(_loc4_ == _vu184.FIGHT_REASON_COMPETEPLAYER || _loc4_ == _vu184.FIGHT_REASON_COMPETENPC)
         {
            API.EnterSystem._or3058(this._UI._qt5137,[_loc3_,_loc1_,_loc2_]);
         }
         else
         {
            API.EnterSystem._or3058(this._UI._qt5137,[_loc3_,_loc1_]);
         }
      }
      
      private function _ic5302() : Boolean
      {
         var _loc1_:int = API.GameData._nc1245("HP");
         return _loc1_ == 0;
      }
      
      override protected function onInitUI() : void
      {
         super.onInitUI();
         (this._UI as _yi4140)._oi5411 = false;
         this._sprit = new Sprite();
         (this._UI._ti3126("Panel_Icon") as JPanel).addChild(this._sprit);
         (this._UI._ti3126("Btn_Analyse") as JButton).setEnabled(false);
         (this._UI._ti3126("Btn_UpAbility") as JButton).setEnabled(false);
      }
      
      private function _vb3184(param1:AWEvent) : void
      {
      }
      
      private function _nm1416(param1:AWEvent) : void
      {
      }
      
      override protected function onDestroyUI(param1:_th143) : void
      {
         super.onDestroyUI(param1);
      }
      
      private function _fu2521() : void
      {
         var _loc9_:String = null;
         var _loc10_:Number = NaN;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:int = 0;
         var _loc16_:Number = NaN;
         var _loc17_:String = null;
         var _loc18_:String = null;
         var _loc19_:int = 0;
         var _loc20_:int = 0;
         var _loc21_:int = 0;
         var _loc22_:int = 0;
         var _loc23_:int = 0;
         var _loc24_:int = 0;
         var _loc25_:int = 0;
         var _loc26_:int = 0;
         var _loc27_:int = 0;
         var _loc28_:int = 0;
         var _loc29_:int = 0;
         var _loc30_:int = 0;
         var _loc31_:int = 0;
         var _loc32_:String = null;
         var _loc33_:int = 0;
         var _loc34_:int = 0;
         var _loc35_:int = 0;
         var _loc36_:int = 0;
         var _loc37_:Object = null;
         var _loc38_:int = 0;
         var _loc39_:JButton = null;
         var _loc40_:int = 0;
         var _loc41_:String = null;
         var _loc1_:int = int(this._fightResult["0"]);
         var _loc2_:int = int(this._fightResult["reason"]);
         var _loc3_:String = "";
         (this._UI._ti3126("Btn_MsgBoard") as JButton).setVisible(false);
         (this._UI._ti3126("Btn_Replay") as JButton).setEnabled(true);
         var _loc4_:Object = API.BattleManager.FightObject;
         var _loc5_:String = API.LanguageManager.GetText(_loc4_["role"]["1"]["Name"]);
         var _loc6_:Boolean = true;
         switch(_loc1_)
         {
            case 0:
               this._sprit.addChild(API.UIManager._tx672("UIResource.Icon.Icon_Lost"));
               break;
            case 1:
               this._sprit.addChild(API.UIManager._tx672("UIResource.Icon.Icon_Win"));
               break;
            case 2:
               this._sprit.addChild(API.UIManager._tx672("UIResource.Icon.Icon_Dogfall"));
         }
         if(_loc2_ == _vu184.FIGHT_REASON_COMPETEPLAYER || _loc2_ == _vu184.FIGHT_REASON_COMPETENPC)
         {
            _loc9_ = _loc4_["role"]["1"]["Name"];
            if(_loc9_.indexOf("name_n") == -1)
            {
               (this._UI._ti3126("Btn_MsgBoard") as JButton).setVisible(true);
            }
            _loc10_ = 0;
            if(this._fightResult["2"] != 0)
            {
               _loc10_ = Number((this._fightResult["2"] / 100).toFixed(2));
            }
            _loc11_ = 0;
            if(this._fightResult["3"] != 0)
            {
               _loc11_ = int(this._fightResult["3"]);
            }
            _loc12_ = API.ObjectFactory._dm2373(API.GameData._hk3213(),"CompeteIndex") + 1;
            _loc13_ = API.GameData._nc1245("CompeteRank");
            _loc14_ = API.GameData._nc1245("CompeteScore");
            _loc15_ = API.GameData._sx1758("Binary_CompeteRank","ID",_loc13_,"endscore");
            _loc16_ = 0;
            if(_loc15_ > _loc14_)
            {
               _loc16_ = Number((_loc15_ / 100 - _loc14_ / 100).toFixed(2));
            }
            if(this._fightResult["1"] == FIGHT_LOGTYPE_COMPETE_NORMAL)
            {
               switch(_loc1_)
               {
                  case 0:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_ArenaActiveFightResultFail",[_loc5_,_loc16_]));
                     _loc3_ = this._rm1773(0,_loc10_,_loc11_,_loc12_);
                     _loc3_ += "<br>" + API.LanguageManager.GetText("Common_ArenaHowAbility");
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
                     break;
                  case 1:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_ArenaActiveFightResultWin",[_loc5_,_loc16_]));
                     _loc3_ = this._rm1773(1,_loc10_,_loc11_,_loc12_);
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
                     break;
                  case 2:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_ArenaActiveFightResultEqual",[_loc5_,_loc16_]));
                     _loc3_ = this._rm1773(2,_loc10_,_loc11_,_loc12_);
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
               }
            }
            else if(this._fightResult["1"] == FIGHT_LOGTYPE_COMPETE_BOSS)
            {
               switch(_loc1_)
               {
                  case 0:
                     _loc17_ = API.GameData._sx1758("Binary_CompeteRank","ID",_loc13_,"Name");
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_ArenaBossFightResultFail",[API.LanguageManager.GetText(_loc17_)]));
                     _loc3_ += API.LanguageManager.GetText("Common_ArenaHowAbility");
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
                     break;
                  case 1:
                     _loc17_ = API.GameData._sx1758("Binary_CompeteRank","ID",_loc13_ - 1,"Name");
                     _loc18_ = API.LanguageManager.GetText("TipRank_" + (_loc13_ + 1).toString());
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_ArenaBossFightResultWin",[API.LanguageManager.GetText(_loc17_),_loc18_]));
                     _loc3_ = this._rm1773(1,_loc10_,_loc11_,_loc12_);
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
                     break;
                  case 2:
                     _loc17_ = API.GameData._sx1758("Binary_CompeteRank","ID",_loc13_,"Name");
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_ArenaBossFightResultEqual",[API.LanguageManager.GetText(_loc17_)]));
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText("");
               }
            }
            else if(this._fightResult["1"] == FIGHT_LOGTYPE_COMPETE_CAT)
            {
               switch(_loc1_)
               {
                  case 0:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_ArenaRandomBossFightResultFail",[API.LanguageManager.GetText("name_n31017")]));
                     _loc3_ += API.LanguageManager.GetText("Common_ArenaHowAbility");
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
                     break;
                  case 1:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_ArenaRandomBossFightResultWin",[API.LanguageManager.GetText("name_n31017")]));
                     _loc3_ = this._rm1773(1,_loc10_,_loc11_,_loc12_);
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
                     break;
                  case 2:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_ArenaRandomBossFightResultEqual",[API.LanguageManager.GetText("name_n31017")]));
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText("");
               }
            }
            else if(this._fightResult["1"] == FIGHT_LOGTYPE_COMPETE_ROLL)
            {
               _loc19_ = API.GameData._nc1245("CompeteLastWin");
               switch(_loc1_)
               {
                  case 0:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_ArenaRandomFightResultFail",[_loc5_,_loc16_]));
                     _loc3_ = this._rm1773(0,_loc10_,_loc11_,_loc12_);
                     _loc3_ += "<br>" + API.LanguageManager.GetText("Common_ArenaLastWinStop");
                     _loc3_ += "<br>" + API.LanguageManager.GetText("Common_ArenaHowAbility");
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
                     break;
                  case 1:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_ArenaRandomFightResultWin",[_loc5_,_loc16_]));
                     _loc3_ = this._rm1773(1,_loc10_,_loc11_,_loc12_);
                     _loc3_ += "<br>" + API.LanguageManager.GetText("Common_ArenaLastWin",[_loc19_ + 1]);
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
                     break;
                  case 2:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_ArenaRandomFightResultEqual",[_loc5_,_loc16_]));
                     _loc3_ = this._rm1773(2,_loc10_,_loc11_,_loc12_);
                     _loc3_ += "<br>" + API.LanguageManager.GetText("Common_ArenaLastWinStop");
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
               }
            }
            else if(this._fightResult["1"] == FIGHT_LOGTYPE_COMPETE_BACKATK)
            {
               switch(_loc1_)
               {
                  case 0:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_ArenaAvengeFightResultFail",[_loc5_,_loc16_]));
                     _loc3_ = this._rm1773(0,_loc10_,_loc11_,_loc12_);
                     _loc3_ += "<br>" + API.LanguageManager.GetText("Common_ArenaHowAbility");
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
                     break;
                  case 1:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_ArenaAvengeFightResultWin",[_loc5_,_loc16_]));
                     _loc3_ = this._rm1773(1,_loc10_,_loc11_,_loc12_);
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
                     break;
                  case 2:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_ArenaAvengeFightResultEqual",[_loc5_,_loc16_]));
                     _loc3_ = this._rm1773(2,_loc10_,_loc11_,_loc12_);
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
               }
            }
         }
         else if(_loc2_ == _vu184.FIGHT_REASON_SLAVE_FREE)
         {
            switch(_loc1_)
            {
               case 0:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_SlaveFreeFightFail",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setText("");
                  break;
               case 1:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_SlaveFreeFighttWin",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setText("");
            }
         }
         else if(_loc2_ == _vu184.FIGHT_REASON_SLAVE_SLAVE)
         {
            switch(_loc1_)
            {
               case 0:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_SlaveSlaveFightFail",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setText("");
                  break;
               case 1:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_SlaveSlaveFightWin",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setText("");
            }
         }
         else if(_loc2_ == _vu184.FIGHT_REASON_SLAVE_HOST)
         {
            switch(_loc1_)
            {
               case 0:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_SlaveHostFightFail",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setText("");
                  break;
               case 1:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_SlaveHostFightWin",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setText("");
            }
         }
         else if(_loc2_ == _vu184.FIGHT_REASON_SLAVE_REVOIT)
         {
            switch(_loc1_)
            {
               case 0:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_SlaveReviotFightFail",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setText("");
                  break;
               case 1:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_SlaveReviotFightWin",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setText("");
            }
         }
         else if(_loc2_ == _vu184.FIGHT_REASON_SLAVE_RESCUE)
         {
            switch(_loc1_)
            {
               case 0:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_SlaveRescueFightFail",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setText("");
                  break;
               case 1:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_SlaveRescueFightWin",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setText("");
            }
         }
         else if(_loc2_ == _vu184.FIGHT_REASON_PUBSCNEEMONSTER || _loc2_ == _vu184.FIGHT_REASON_FIGHT || _loc2_ == _vu184.FIGHT_REASON_CLONESCENE || _loc2_ == _vu184.FIGHT_REASON_SINGLEGATE)
         {
            _loc20_ = int(this._fightResult["1"]);
            _loc21_ = int(this._fightResult["2"]);
            _loc22_ = int(this._fightResult["3"]);
            _loc23_ = int(this._fightResult["4"]);
            _loc24_ = int(this._fightResult["5"]);
            _loc25_ = int(this._fightResult["6"]);
            _loc26_ = int(_loc4_["role"]["1"]["Level"]);
            if(_loc20_ == FIGHT_LOGTYPE_FIGHT_OUTCITY)
            {
               switch(_loc1_)
               {
                  case 0:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_OutCityFightResultFail",[_loc5_]));
                     _loc3_ = this._qv2927(0,_loc21_,_loc22_,_loc23_,_loc24_);
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
                     break;
                  case 1:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_OutCityFightResultWin",[_loc5_]));
                     _loc3_ = this._qv2927(1,_loc21_,_loc22_,_loc23_,_loc24_);
                     if(_loc25_ > 0)
                     {
                        if(_loc3_ == "")
                        {
                           _loc3_ += this._di2909(this._fightResult);
                        }
                        else
                        {
                           _loc3_ += "<br>" + this._di2909(this._fightResult);
                        }
                     }
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
                     break;
                  case 2:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_OutCityFightResultEqual",[_loc5_]));
                     _loc3_ = this._qv2927(2,_loc21_,_loc22_,_loc23_,_loc24_);
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
               }
            }
            else if(_loc20_ == FIGHT_LOGTYPE_FIGHT_SGate)
            {
               _loc21_ = API.GameData._nc1245("SGateExp");
               switch(_loc1_)
               {
                  case 0:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_OutCityFightResultFail",[_loc5_]));
                     _loc3_ = this._qv2927(0,_loc21_,_loc22_,_loc23_,_loc24_,true);
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
                     break;
                  case 1:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_OutCityFightResultWin",[_loc5_]));
                     _loc3_ = this._qv2927(1,_loc21_,_loc22_,_loc23_,_loc24_,true);
                     if(_loc25_ > 0)
                     {
                        if(_loc3_ == "")
                        {
                           _loc3_ += this._di2909(this._fightResult);
                        }
                        else
                        {
                           _loc3_ += "<br>" + this._di2909(this._fightResult);
                        }
                     }
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
                     break;
                  case 2:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_OutCityFightResultEqual",[_loc5_]));
                     _loc3_ = this._qv2927(2,_loc21_,_loc22_,_loc23_,_loc24_,true);
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
               }
            }
            else
            {
               (this._UI._ti3126("Btn_Replay") as JButton).setEnabled(false);
               _loc28_ = API.GameData._nc1245("AtSubTollGate");
               _loc29_ = API.GameData._nc1245("AtFightMonstePointID");
               _loc30_ = API.GameData._nc1245("PassFightMonsterPointID");
               _loc31_ = API.GameData._nc1245("AtTollGateID");
               _loc32_ = API.GameData._sx1758("Binary_TollGate","ConfigID",_loc31_,"ConfigName");
               _loc33_ = API.GameData._sx1758("Binary_SubTollGate","ID",_loc28_,"Seq");
               _loc34_ = API.GameData._sx1758("Binary_FightMonsterPoint","ID",_loc29_,"Seq");
               _loc35_ = API.GameData._sx1758("Binary_TollGate","ConfigID",_loc31_,"MonsterGroupAmount");
               _loc36_ = int(100 * (_loc33_ * 5 + _loc34_) / _loc35_);
               if(_loc29_ == _loc30_)
               {
                  _loc36_ = 100;
               }
               _loc37_ = _loc4_["role"];
               _loc38_ = API.ObjectTool.GetObjectLength(_loc37_);
               _loc5_ = API.LanguageManager.GetText(_loc37_[(_loc38_ - 1).toString()]["Name"]);
               _loc26_ = int(_loc37_[(_loc38_ - 1).toString()]["Level"]);
               switch(_loc1_)
               {
                  case 0:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_TollGateFightResultFail",[_loc5_]));
                     _loc3_ += this._qv2927(0,_loc21_,_loc22_,_loc23_,_loc24_);
                     if(_loc2_ == _vu184.FIGHT_REASON_CLONESCENE)
                     {
                        _loc3_ += "<br>" + API.LanguageManager.GetText("Common_TollGateFail",[API.LanguageManager.GetText(_loc32_)]);
                        _loc3_ += "<br>" + API.LanguageManager.GetText("Common_TollGatePassPer",[_loc36_.toString() + "%"]);
                     }
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
                     break;
                  case 1:
                     (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_TollGateFightResultWin",[_loc5_]));
                     _loc3_ += this._qv2927(1,_loc21_,_loc22_,_loc23_,_loc24_);
                     if(_loc25_ > 0)
                     {
                        if(_loc3_ == "")
                        {
                           _loc3_ += this._di2909(this._fightResult);
                        }
                        else
                        {
                           _loc3_ += "<br>" + this._di2909(this._fightResult);
                        }
                     }
                     if(_loc3_ == "")
                     {
                        _loc6_ = false;
                     }
                     if(_loc2_ == _vu184.FIGHT_REASON_CLONESCENE)
                     {
                        if(_loc3_ == "")
                        {
                           _loc3_ += API.LanguageManager.GetText("Common_TollGatePassPer",[_loc36_.toString() + "%"]);
                        }
                        else
                        {
                           _loc3_ += "<br>" + API.LanguageManager.GetText("Common_TollGatePassPer",[_loc36_.toString() + "%"]);
                        }
                     }
                     (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
               }
            }
            _loc27_ = API.GameData._nc1245("Level");
            if(_loc27_ >= _loc26_ + 20)
            {
               if(_loc3_ == "")
               {
                  _loc3_ = API.LanguageManager.GetText("Common_HighLevelNoReward");
               }
               else
               {
                  _loc3_ += "<br>" + API.LanguageManager.GetText("Common_HighLevelNoReward");
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
               }
            }
         }
         else if(_loc2_ == _vu184.FIGHT_REASON_PK)
         {
            (this._UI._ti3126("Btn_MsgBoard") as JButton).setVisible(true);
            switch(_loc1_)
            {
               case 0:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_PKFightResultFail",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText("");
                  break;
               case 1:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_PKFightResultWin",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText("");
                  break;
               case 2:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_PKFightResultEqual",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText("");
            }
         }
         else if(_loc2_ == _vu184.FIGHT_REASON_HALLTRAINROB)
         {
            switch(_loc1_)
            {
               case 0:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_HallTrainFightResultFail",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText("");
                  break;
               case 1:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_HallTrainFightResultWin",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText("");
            }
         }
         else if(_loc2_ == _vu184.FIGHT_REASON_HOME_EGG_ROB)
         {
            switch(_loc1_)
            {
               case 0:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_HomeEggRobFail",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText("");
                  break;
               case 1:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_HomeEggRobWin",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText("");
            }
         }
         else if(_loc2_ == _vu184.FIGHT_REASON_HOME_EGG_CHUCK)
         {
            switch(_loc1_)
            {
               case 0:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_HomeEggCHUCKFail",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText("");
                  break;
               case 1:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_HomeEggCHUCKWin",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText("");
            }
         }
         else if(_loc2_ == _vu184.FIGHT_REASON_BEAST)
         {
            if(this._ic5302())
            {
               (this._UI._ti3126("Btn_Replay") as JButton).setEnabled(false);
            }
            _loc20_ = int(this._fightResult["1"]);
            _loc21_ = int(this._fightResult["2"]);
            _loc22_ = int(this._fightResult["3"]);
            _loc23_ = int(this._fightResult["4"]);
            _loc24_ = int(this._fightResult["5"]);
            _loc25_ = int(this._fightResult["6"]);
            _loc26_ = int(_loc4_["role"]["1"]["Level"]);
            _loc3_ += this._qv2927(1,_loc21_,_loc22_,_loc23_,_loc24_);
            if(_loc25_ > 0)
            {
               if(_loc3_ == "")
               {
                  _loc3_ += this._di2909(this._fightResult);
               }
               else
               {
                  _loc3_ += "<br>" + this._di2909(this._fightResult);
               }
            }
            switch(_loc1_)
            {
               case 0:
                  _loc39_ = this._UI._ti3126("Btn_Replay") as JButton;
                  _loc39_.setEnabled(false);
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_OutCityFightResultFail",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setText("");
                  break;
               case 1:
                  (this._UI._ti3126("Txt_FightResult") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_OutCityFightResultWin",[_loc5_]));
                  (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setText("");
                  _loc40_ = API.GameData._nc1245("Level");
                  if(_loc40_ >= _loc26_ + 20)
                  {
                     if(_loc3_ == "")
                     {
                        _loc3_ = API.LanguageManager.GetText("Common_HighLevelNoReward");
                     }
                     else
                     {
                        _loc3_ += "<br>" + API.LanguageManager.GetText("Common_HighLevelNoReward");
                     }
                  }
            }
            (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
         }
         while(_loc3_.indexOf("#000000") != -1)
         {
            _loc3_ = _loc3_.replace("#000000","#ffffff");
         }
         var _loc7_:String = API.LanguageManager.GetText("Common_ArenaHowAbility");
         if(_loc3_.indexOf(_loc7_) != -1)
         {
            _loc3_ = _loc3_.replace(_loc7_,"");
         }
         if(_loc3_ == "")
         {
            (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(API.LanguageManager.GetText("Common_FightNoRewardGet"));
         }
         else if(_loc3_ == API.LanguageManager.GetText("Common_HighLevelNoReward"))
         {
            _loc3_ += "<br>" + API.LanguageManager.GetText("Common_FightNoRewardGet");
            (this._UI._ti3126("Txt_FightReward") as MultilineLabel).setHtmlText(_loc3_);
         }
         else
         {
            _loc41_ = API.LanguageManager.GetText("Common_HighLevelNoReward");
            if(_loc3_.indexOf(_loc41_) != -1)
            {
               _loc3_ = _loc3_.replace("<br>" + _loc41_,"");
            }
            if(_loc2_ == _vu184.FIGHT_REASON_SINGLEGATE)
            {
               API.GameData._gf2347(_loc3_);
            }
            else if(_loc6_)
            {
               API.GameData._gf2347(API.LanguageManager.GetText("Common_FightResultGet") + "    " + _loc3_);
            }
            else
            {
               API.GameData._gf2347(_loc3_);
            }
         }
         var _loc8_:String = API.LanguageManager.GetText("Common_SelfCreateHurt",[_loc5_,this._fightResult["ItemRightDamage"]]) + "<br>" + API.LanguageManager.GetText("Common_EnemyCreateHurt",[_loc5_,this._fightResult["ItemLeftDamage"]]) + "<br>" + API.LanguageManager.GetText("Common_ViewFightInfo");
         (this._UI._ti3126("Txt_FightAnalyse") as MultilineLabel).setHtmlText(_loc8_);
      }
      
      private function _di2909(param1:Object) : String
      {
         var _loc6_:String = null;
         var _loc2_:int = int(param1["6"]);
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc6_ = param1[(_loc4_ + 7).toString()];
            _loc3_.push(API.LanguageManager.GetText(_loc6_));
            _loc4_++;
         }
         return _loc3_.join("  ,  ");
      }
      
      private function _la1027(param1:AWEvent) : void
      {
         var _loc2_:_lf5352 = API.UIManager._yl2750(_lf5352);
         if(_loc2_ != null)
         {
            _loc2_._sx1945(null);
         }
      }
      
      private function _rn5101() : void
      {
         var _loc1_:_ff2940 = new _ff2940();
         var _loc2_:Object = API.BattleManager.FightObject;
         var _loc3_:String = API.LanguageManager.GetText(_loc2_["role"]["0"]["Name"]);
         var _loc4_:String = API.LanguageManager.GetText(_loc2_["role"]["1"]["Name"]);
         var _loc5_:String = API.BattleManager.FileURL;
         var _loc6_:int = _loc5_.indexOf("/",7);
         _loc5_ = _loc5_.substr(_loc6_ + 1,_loc5_.length - 1);
         _loc1_._yi4615(_loc2_["reason"]);
         var _loc7_:String = API.LanguageManager.GetText("Common_FightCollectionName",[_loc3_,_loc4_]);
         _loc1_._xf2992(_loc7_);
         _loc1_._xf2992(_loc5_);
         API.CustomSever._pp4117(_ek3774.CLIENT_CUSTOM_SAVEFIGHT,_loc1_);
      }
   }
}

