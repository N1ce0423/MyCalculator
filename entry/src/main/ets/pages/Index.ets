@Entry
@Component
struct Index {
  @State expression: string = ''
  @State result: string = '0'

  private buttons: string[] = [
    'C', '÷', '×', '⌫',
    '7', '8', '9', '-',
    '4', '5', '6', '+',
    '1', '2', '3', '=',
    '%', '0', '.', ''
  ]

  build() {
    Column() {
      // 1. 显示区域
      Column() {
        Text(this.expression)
          .fontSize(30)
          .fontColor(Color.Gray)
          .width('100%')
          .textAlign(TextAlign.End)
          .padding({ right: 20, top: 20 })

        Text(this.result)
          .fontSize(60)
          .fontWeight(FontWeight.Bold)
          .width('100%')
          .textAlign(TextAlign.End)
          .padding({ right: 20, bottom: 20 })
      }
      .height('35%')
      .width('100%')
      .justifyContent(FlexAlign.End)
      .backgroundColor('#F8F8F8')

      Grid() {
        ForEach(this.buttons, (item: string) => {
          GridItem() {
            if (item !== '') {
              Button(item)
                .width(70)
                .height(70)
                .type(ButtonType.Normal)
                .borderRadius(35)
                .fontSize(28)
                .backgroundColor(this.getBtnColor(item))
                .fontColor(this.getBtnTextColor(item))
                .onClick(() => {
                  this.onButtonClick(item)
                })
            }
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr 1fr')
      .rowsGap(15)
      .columnsGap(15)
      .padding(20)
      .width('100%')
      .height('65%')
    }
    .height('100%')
    .width('100%')
  }

  getBtnColor(text: string): ResourceColor {
    if (['C', '⌫', '%'].includes(text)) return '#D4D4D2'; // 浅灰
    if (['÷', '×', '-', '+', '='].includes(text)) return '#FF9500'; // 橙色
    return '#505050';
  }

  getBtnTextColor(text: string): ResourceColor {
    if (['C', '⌫', '%'].includes(text)) return Color.Black;
    return Color.White;
  }

  onButtonClick(text: string) {
    if (text === '') return;

    if (text === 'C') {
      this.expression = '';
      this.result = '0';
    } else if (text === '⌫') {
      this.expression = this.expression.slice(0, -1);
    } else if (text === '=') {
      try {
        this.calculate();
      } catch (e) {
        this.result = 'Error';
      }
    } else {
      if (['+', '-', '×', '÷'].includes(text)) {
        this.expression += ' ' + text + ' ';
      } else {
        this.expression += text;
      }
    }
  }

  calculate() {
    let exp = this.expression.replace(/×/g, '*').replace(/÷/g, '/').trim();

    if (!exp) return;

    try {
      let calcResult = this.computeExpression(exp);
      this.result = calcResult.toString();
    } catch (e) {
      this.result = 'Error';
      console.error('Calculation Error:', e);
    }
  }

  computeExpression(exp: string): number {
    let tokens = exp.split(/([\+\-\*\/])/).map(t => t.trim()).filter(t => t.length > 0);

    for (let i = 0; i < tokens.length; i++) {
      if (tokens[i] === '*' || tokens[i] === '/') {
        let prev = parseFloat(tokens[i - 1]);
        let next = parseFloat(tokens[i + 1]);
        let tempResult = 0;

        if (tokens[i] === '*') {
          tempResult = prev * next;
        } else {
          if (next === 0) throw new Error("Division by zero");
          tempResult = prev / next;
        }

        tokens.splice(i - 1, 3, tempResult.toString());

        i = i - 1;
      }
    }

    let finalResult = parseFloat(tokens[0]);
    for (let i = 1; i < tokens.length; i += 2) {
      let operator = tokens[i];
      let nextNum = parseFloat(tokens[i + 1]);

      if (operator === '+') {
        finalResult += nextNum;
      } else if (operator === '-') {
        finalResult -= nextNum;
      }
    }

    return finalResult;
  }
}